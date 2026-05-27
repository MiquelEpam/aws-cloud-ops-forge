from __future__ import annotations

import time
from typing import Callable, TypeVar

from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

T = TypeVar("T")


REQUESTS_TOTAL = Counter(
    "http_requests_total",
    "Total HTTP requests",
    labelnames=("method", "path", "status_code"),
)

REQUEST_DURATION_SECONDS = Histogram(
    "http_request_duration_seconds",
    "HTTP request duration in seconds",
    labelnames=("method", "path"),
    buckets=(0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10),
)


def instrument(handler: Callable[[], T], *, method: str, path: str, status_code: str) -> T:
    start = time.perf_counter()
    try:
        return handler()
    finally:
        REQUESTS_TOTAL.labels(method=method, path=path, status_code=status_code).inc()
        REQUEST_DURATION_SECONDS.labels(method=method, path=path).observe(time.perf_counter() - start)


def prometheus_payload() -> tuple[bytes, str]:
    return generate_latest(), CONTENT_TYPE_LATEST

