"""Payment transfer endpoints."""
from fastapi import APIRouter, Depends, Header, HTTPException, status
from sqlalchemy.orm import Session

from app.core.exceptions import ConflictError, InsufficientFundsError, NotFoundError
from app.core.idempotency import validate_idempotency_key
from app.database.session import get_db
from app.schemas.payment import PaymentCreate, PaymentRead
from app.services.payment_service import create_transfer

router = APIRouter(prefix="/payments", tags=["payments"])


@router.post("/transfers", response_model=PaymentRead, status_code=status.HTTP_201_CREATED)
def post_transfer(
    payload: PaymentCreate,
    idempotency_key: str | None = Header(default=None, alias="Idempotency-Key"),
    db: Session = Depends(get_db),
):
    try:
        key = validate_idempotency_key(idempotency_key)
        return create_transfer(db, payload, key)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except NotFoundError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except InsufficientFundsError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
    except ConflictError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
