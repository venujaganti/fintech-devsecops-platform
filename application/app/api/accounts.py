"""Account endpoints."""
from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.database.session import get_db
from app.schemas.account import AccountCreate, AccountRead
from app.services.account_service import create_account, list_accounts

router = APIRouter(prefix="/accounts", tags=["accounts"])


@router.post("", response_model=AccountRead, status_code=status.HTTP_201_CREATED)
def post_account(payload: AccountCreate, db: Session = Depends(get_db)):
    return create_account(db, payload)


@router.get("", response_model=list[AccountRead])
def get_accounts(limit: int = 100, db: Session = Depends(get_db)):
    return list_accounts(db, limit=max(1, min(limit, 100)))
