from __future__ import annotations

import logging
import os

from pythonjsonlogger.json import JsonFormatter


class _DefaultFieldsFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        record.service = os.getenv("SERVICE_NAME", "demo-api")
        record.env = os.getenv("ENVIRONMENT_NAME", "local")
        return True


class _SafeJsonFormatter(JsonFormatter):
    def add_fields(self, log_record, record, message_dict) -> None:
        super().add_fields(log_record, record, message_dict)
        log_record.setdefault("service", os.getenv("SERVICE_NAME", "demo-api"))
        log_record.setdefault("env", os.getenv("ENVIRONMENT_NAME", "local"))
        log_record.setdefault("request_id", None)
        log_record.setdefault("status_code", None)


def configure_logging() -> None:
    root = logging.getLogger()
    root.setLevel(os.getenv("LOG_LEVEL", "INFO").upper())

    handler = logging.StreamHandler()
    formatter = _SafeJsonFormatter("%(asctime)s %(levelname)s %(name)s %(message)s")
    handler.setFormatter(formatter)
    handler.addFilter(_DefaultFieldsFilter())

    root.handlers.clear()
    root.addHandler(handler)

