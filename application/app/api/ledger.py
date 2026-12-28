"""Read-only ledger endpoints."""
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database.session import get_db
from app.schemas.ledger import LedgerEntryRead
from app.services.ledger_service import list_account_entries

router = APIRouter(prefix="/ledger", tags=["ledger"])


@router.get("/accounts/{account_id}", response_model=list[LedgerEntryRead])
def get_account_ledger(account_id: str, limit: int = 100, db: Session = Depends(get_db)):
    from uuid import UUID
    return list_account_entries(db, UUID(account_id), max(1, min(limit, 100)))
