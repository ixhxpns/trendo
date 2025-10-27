import json
import logging
import os
import time
import uuid
from contextvars import ContextVar
from typing import Any, Dict


# Request-scoped context
request_id_var: ContextVar[str | None] = ContextVar("request_id", default=None)


class RequestIdFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:  # type: ignore[override]
        setattr(record, "request_id", request_id_var.get())
        return True


def setup_logging() -> None:
    """Configure logging to use ONLY Better Stack (Logtail). Token is required."""
    if getattr(setup_logging, "_configured", False):  # type: ignore[attr-defined]
        return

    level = os.getenv("LOG_LEVEL", "INFO").upper()
    token = os.getenv("BETTERSTACK_SOURCE_TOKEN")
    if not token:
        raise RuntimeError("BETTERSTACK_SOURCE_TOKEN (or LOGTAIL_TOKEN) must be set for logging")

    try:
        from logtail import LogtailHandler  # type: ignore
    except Exception as exc:
        raise RuntimeError("logtail package is required for Better Stack logging. pip install logtail") from exc

    root = logging.getLogger()
    root.setLevel(level)
    for h in list(root.handlers):
        root.removeHandler(h)

    rid_filter = RequestIdFilter()
    host = os.getenv("BETTERSTACK_HOST")
    kwargs: Dict[str, Any] = {"source_token": token}
    if host:
        kwargs["host"] = host
    handler = LogtailHandler(**kwargs)
    handler.setLevel(level)
    handler.addFilter(rid_filter)
    root.addHandler(handler)

    # Ensure key module loggers are at least INFO
    for name in ("api", "v3", "gemini", "ai_stylist"):
        logging.getLogger(name).setLevel(logging.INFO)

    setup_logging._configured = True  # type: ignore[attr-defined]


def new_request_id() -> str:
    return str(uuid.uuid4())


def set_request_id(value: str | None) -> None:
    request_id_var.set(value)


def get_request_id() -> str | None:
    try:
        return request_id_var.get()
    except LookupError:
        return None


