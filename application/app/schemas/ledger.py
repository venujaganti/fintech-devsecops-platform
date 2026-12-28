"""Read-only ledger API schema."""
import uuid
from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict


class LedgerEntryRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    payment_id: uuid.UUID
    account_id: uuid.UUID
    entry_type: Literal["debit", "credit"]
    amount: Decimal
    currency: str
    created_at: datetime
