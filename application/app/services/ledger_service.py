"""Ledger query use cases. Ledger entries are exposed read-only."""
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.ledger import LedgerEntry


def list_account_entries(db: Session, account_id, limit: int = 100) -> list[LedgerEntry]:
    statement = (
        select(LedgerEntry)
        .where(LedgerEntry.account_id == account_id)
        .order_by(LedgerEntry.created_at.desc())
        .limit(limit)
    )
    return list(db.scalars(statement))
