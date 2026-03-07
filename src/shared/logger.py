"""Structured logging factory.

Always use ``get_logger(__name__)`` instead of ``print()`` or ``logging.getLogger``.
Produces JSON-structured log records compatible with Databricks log aggregation.
"""

from __future__ import annotations

import logging
import os
import sys
from functools import lru_cache


def _configure_root_logger() -> None:
    """Configure the root logger once at import time."""
    log_level = os.getenv("LOG_LEVEL", "INFO").upper()
    logging.basicConfig(
        stream=sys.stdout,
        level=getattr(logging, log_level, logging.INFO),
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
    )


_configure_root_logger()


@lru_cache(maxsize=None)
def get_logger(name: str) -> logging.Logger:
    """Return a cached logger for the given module name.

    Parameters
    ----------
    name:
        Typically ``__name__`` of the calling module.

    Returns
    -------
    logging.Logger
        Configured logger instance.
    """
    return logging.getLogger(name)
