"""Notification utilities for Databricks jobs."""

from __future__ import annotations

import os

from src.shared.logger import get_logger

logger = get_logger(__name__)


def send_slack_notification(message: str, webhook_url: str | None = None) -> None:
    """Send a Slack notification via webhook.

    Parameters
    ----------
    message:
        Message text to send.
    webhook_url:
        Slack webhook URL. Falls back to SLACK_WEBHOOK_URL env var.
    """
    import urllib.request

    url = webhook_url or os.getenv("SLACK_WEBHOOK_URL")
    if not url:
        logger.warning("SLACK_WEBHOOK_URL not set, skipping notification")
        return

    import json

    payload = json.dumps({"text": message}).encode("utf-8")
    req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            logger.info("Slack notification sent", extra={"status": resp.status})
    except Exception as exc:
        logger.error("Failed to send Slack notification", extra={"error": str(exc)})
