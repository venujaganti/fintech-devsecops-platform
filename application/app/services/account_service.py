"""Account use cases."""
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundError
from app.models.account import Account
from app.schemas.account import AccountCreate


def create_account(db: Session, payload: AccountCreate) -> Account:
    account = Account(
        owner_reference=payload.owner_reference,
        currency=payload.currency,
    )
    db.add(account)
    db.commit()
    db.refresh(account)
    return account


def get_account(db: Session, account_id) -> Account:
    account = db.scalar(select(Account).where(Account.id == account_id))
    if account is None:
        raise NotFoundError("Account not found")
    return account


def list_accounts(db: Session, limit: int = 100) -> list[Account]:
    return list(db.scalars(select(Account).order_by(Account.created_at.desc()).limit(limit)))
