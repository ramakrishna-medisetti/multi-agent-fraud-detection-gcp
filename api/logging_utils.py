import json
import logging
import sys
from datetime import datetime, timezone
from typing import Any, Dict, Optional


class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        log_record: Dict[str, Any] = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "severity": record.levelname,
            "logger": record.name,
            "message": record.getMessage(),
        }

        if hasattr(record, "request_id"):
            log_record["request_id"] = record.request_id

        if hasattr(record, "transaction_id"):
            log_record["transaction_id"] = record.transaction_id

        if hasattr(record, "final_action"):
            log_record["final_action"] = record.final_action

        if hasattr(record, "decision_status"):
            log_record["decision_status"] = record.decision_status

        if hasattr(record, "latency_ms"):
            log_record["latency_ms"] = record.latency_ms

        if record.exc_info:
            log_record["exception"] = self.formatException(record.exc_info)

        return json.dumps(log_record)


def get_json_logger(name: str) -> logging.Logger:
    logger = logging.getLogger(name)

    if logger.handlers:
        return logger

    logger.setLevel(logging.INFO)

    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())

    logger.addHandler(handler)
    logger.propagate = False

    return logger


def log_event(
    logger: logging.Logger,
    message: str,
    severity: str = "INFO",
    request_id: Optional[str] = None,
    transaction_id: Optional[str] = None,
    final_action: Optional[str] = None,
    decision_status: Optional[str] = None,
    latency_ms: Optional[float] = None,
) -> None:
    extra = {
        "request_id": request_id,
        "transaction_id": transaction_id,
        "final_action": final_action,
        "decision_status": decision_status,
        "latency_ms": latency_ms,
    }

    if severity.upper() == "ERROR":
        logger.error(message, extra=extra)
    elif severity.upper() == "WARNING":
        logger.warning(message, extra=extra)
    else:
        logger.info(message, extra=extra)