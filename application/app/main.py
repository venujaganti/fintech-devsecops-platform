"""FastAPI application entry point."""
import logging
import time

from fastapi import FastAPI, Request, Response

from app.api.accounts import router as accounts_router
from app.api.health import router as health_router
from app.api.ledger import router as ledger_router
from app.api.payments import router as payments_router
from app.config import settings
from app.core.logging import configure_logging
from app.metrics import HTTP_REQUEST_DURATION, HTTP_REQUESTS, metrics_payload
from app.middleware.request_id import RequestIDMiddleware
from app.middleware.security_headers import SecurityHeadersMiddleware

configure_logging(settings.log_level)
logger = logging.getLogger(__name__)

app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
    docs_url="/docs" if settings.environment != "prod" else None,
    redoc_url=None,
)
app.add_middleware(RequestIDMiddleware)
app.add_middleware(SecurityHeadersMiddleware)


@app.middleware("http")
async def observe_requests(request: Request, call_next):
    started = time.perf_counter()
    response = await call_next(request)
    route = request.scope.get("route")
    route_label = getattr(route, "path", "unmatched")
    elapsed = time.perf_counter() - started
    HTTP_REQUESTS.labels(
        request.method, route_label, str(response.status_code)
    ).inc()
    HTTP_REQUEST_DURATION.labels(request.method, route_label).observe(elapsed)
    logger.info(
        "http_request",
        extra={"request_id": getattr(request.state, "request_id", None)},
    )
    return response


app.include_router(health_router, prefix=settings.api_v1_prefix)
app.include_router(accounts_router, prefix=settings.api_v1_prefix)
app.include_router(payments_router, prefix=settings.api_v1_prefix)
app.include_router(ledger_router, prefix=settings.api_v1_prefix)


@app.get("/", tags=["root"])
def root() -> dict[str, str]:
    return {"service": settings.app_name, "version": "0.1.0"}


@app.get("/metrics", include_in_schema=False)
def metrics() -> Response:
    if not settings.metrics_enabled:
        return Response(status_code=404)
    payload, content_type = metrics_payload()
    return Response(content=payload, media_type=content_type)
