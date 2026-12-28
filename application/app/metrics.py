"""Prometheus metrics with bounded-cardinality labels."""
from prometheus_client import Counter, Histogram, generate_latest
from prometheus_client import CONTENT_TYPE_LATEST

HTTP_REQUESTS = Counter(
    "fintech_http_requests_total",
    "Total HTTP requests handled by the API.",
    ["method", "route", "status_code"],
)
HTTP_REQUEST_DURATION = Histogram(
    "fintech_http_request_duration_seconds",
    "HTTP request duration in seconds.",
    ["method", "route"],
)


def metrics_payload() -> tuple[bytes, str]:
    """Return Prometheus exposition bytes and content type."""
    return generate_latest(), CONTENT_TYPE_LATEST
