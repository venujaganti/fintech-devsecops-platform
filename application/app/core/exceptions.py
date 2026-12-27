"""Domain exceptions mapped by API handlers."""


class DomainError(Exception):
    """Base class for expected business-rule failures."""


class NotFoundError(DomainError):
    """Requested resource does not exist."""


class ConflictError(DomainError):
    """Request conflicts with current state."""


class InsufficientFundsError(DomainError):
    """Source account does not have sufficient funds."""
