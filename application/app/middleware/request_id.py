"""Attach a validated or generated request ID to every response."""
import re
import uuid

from starlette.middleware.base import BaseHTTPMiddleware

_REQUEST_ID = re.compile(r"^[A-Za-z0-9._-]{1,64}$")


class RequestIDMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request, call_next):
        candidate = request.headers.get("X-Request-ID", "")
        request_id = candidate if _REQUEST_ID.fullmatch(candidate) else str(uuid.uuid4())
        request.state.request_id = request_id
        response = await call_next(request)
        response.headers["X-Request-ID"] = request_id
        return response
