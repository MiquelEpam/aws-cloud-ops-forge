from __future__ import annotations

import logging
import os
import time
import uuid

from fastapi import FastAPI, Request, Response

from .logging_config import configure_logging
from .metrics import instrument, prometheus_payload

configure_logging()
log = logging.getLogger("demo_api")

app = FastAPI(title="aws-cloud-ops-forge demo api", version="0.1.0")


@app.middleware("http")
async def request_context(request: Request, call_next):
    request_id = request.headers.get("x-request-id") or str(uuid.uuid4())
    start = time.perf_counter()
    try:
        response: Response = await call_next(request)
        return response
    finally:
        elapsed_ms = (time.perf_counter() - start) * 1000
        status_code = getattr(locals().get("response", None), "status_code", 500)
        log.info(
            "request_complete",
            extra={
                "request_id": request_id,
                "status_code": status_code,
                "method": request.method,
                "path": request.url.path,
                "elapsed_ms": round(elapsed_ms, 2),
            },
        )


@app.get("/health")
def health():
    return {"status": "ok", "env": os.getenv("ENVIRONMENT_NAME", "local")}


@app.get("/orders")
def list_orders(request: Request):
    # Demo endpoint with simple metrics + structured logs.
    def handler():
        return {
            "items": [
                {"id": "ord_001", "status": "brewing"},
                {"id": "ord_002", "status": "packaging"},
            ]
        }

    return instrument(handler, method="GET", path="/orders", status_code="200")


@app.get("/metrics")
def metrics():
    payload, content_type = prometheus_payload()
    return Response(content=payload, media_type=content_type)

