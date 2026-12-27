"""Atomic mock payment transfers and double-entry ledger posting."""
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.exceptions import ConflictError, InsufficientFundsError, NotFoundError
from app.models.account import Account
from app.models.ledger import LedgerEntry
from app.models.payment import Payment
from app.schemas.payment import PaymentCreate


def _matches_request(existing: Payment, payload: PaymentCreate) -> bool:
    return (
        existing.source_account_id == payload.source_account_id
        and existing.destination_account_id == payload.destination_account_id
        and existing.amount == payload.amount
        and existing.currency == payload.currency
    )


def create_transfer(db: Session, payload: PaymentCreate, idempotency_key: str) -> Payment:
    """Transfer funds once, storing the payment and both ledger legs atomically."""
    existing = db.scalar(
        select(Payment).where(Payment.idempotency_key == idempotency_key)
    )
    if existing is not None:
        if not _matches_request(existing, payload):
            raise ConflictError("Idempotency key was already used for a different request")
        return existing

    if payload.source_account_id == payload.destination_account_id:
        raise ConflictError("Source and destination accounts must differ")

    try:
        # Consistent lock ordering reduces deadlock risk between opposite transfers.
        accounts = list(
            db.scalars(
                select(Account)
                .where(Account.id.in_([
                    payload.source_account_id, payload.destination_account_id
                ]))
                .order_by(Account.id)
                .with_for_update()
            )
        )
        by_id = {account.id: account for account in accounts}
        source = by_id.get(payload.source_account_id)
        destination = by_id.get(payload.destination_account_id)
        if source is None or destination is None:
            raise NotFoundError("Source or destination account not found")
        if source.status != "active" or destination.status != "active":
            raise ConflictError("Both accounts must be active")
        if source.currency != payload.currency or destination.currency != payload.currency:
            raise ConflictError("Payment currency must match both account currencies")
        if source.balance < payload.amount:
            raise InsufficientFundsError("Insufficient funds")

        payment = Payment(
            idempotency_key=idempotency_key,
            source_account_id=source.id,
            destination_account_id=destination.id,
            amount=payload.amount,
            currency=payload.currency,
            status="completed",
        )
        source.balance -= payload.amount
        destination.balance += payload.amount
        db.add(payment)
        db.flush()

        db.add_all([
            LedgerEntry(
                payment_id=payment.id, account_id=source.id,
                entry_type="debit", amount=payload.amount, currency=payload.currency,
            ),
            LedgerEntry(
                payment_id=payment.id, account_id=destination.id,
                entry_type="credit", amount=payload.amount, currency=payload.currency,
            ),
        ])
        db.commit()
        db.refresh(payment)
        return payment
    except IntegrityError as exc:
        # Concurrent requests can both pass the initial lookup. The unique
        # database constraint chooses one winner; the loser replays that result.
        db.rollback()
        existing = db.scalar(
            select(Payment).where(Payment.idempotency_key == idempotency_key)
        )
        if existing is not None:
            if not _matches_request(existing, payload):
                raise ConflictError(
                    "Idempotency key was already used for a different request"
                ) from exc
            return existing
        raise
    except Exception:
        db.rollback()
        raise
