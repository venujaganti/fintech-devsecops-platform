"""Idempotency-key validation helpers."""
import re

_KEY_PATTERN = re.compile(r"^[A-Za-z0-9._:-]{8,128}$")


def validate_idempotency_key(value: str | None) -> str:
    """Validate a caller-provided key; never generate one silently."""
    if value is None or not _KEY_PATTERN.fullmatch(value):
        raise ValueError("Idempotency-Key must be 8-128 safe ASCII characters")
    return value
