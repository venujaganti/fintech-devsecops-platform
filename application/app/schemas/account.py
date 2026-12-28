"""Account API schemas."""
import uuid
from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class AccountCreate(BaseModel):
    owner_reference: str = Field(min_length=1, max_length=64, pattern=r"^[A-Za-z0-9_-]+$")
    currency: str = Field(default="INR", min_length=3, max_length=3, pattern=r"^[A-Z]{3}$")


class AccountRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    owner_reference: str
    currency: str
    balance: Decimal
    status: Literal["active", "frozen", "closed"]
    created_at: datetime
