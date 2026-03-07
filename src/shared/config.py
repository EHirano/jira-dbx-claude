"""Environment-aware configuration loader.

Always use ``get_config()`` instead of accessing environment variables directly.
This ensures consistent behavior across local dev, CI, and Databricks runtimes.
"""

from __future__ import annotations

import os
from dataclasses import dataclass, field
from functools import lru_cache


@dataclass(frozen=True)
class Config:
    """Immutable runtime configuration resolved from environment variables."""

    environment: str
    catalog_name: str
    project: str
    aws_region: str
    raw_bucket_prefix: str
    checkpoints_bucket_prefix: str

    def raw_path(self, source: str) -> str:
        """S3 path for raw (landing zone) data for a given source."""
        return f"s3://{self.raw_bucket_prefix}-{self.environment}/{source}/"

    def checkpoint_path(self, source: str) -> str:
        """S3 path for DLT streaming checkpoints for a given source."""
        return f"s3://{self.checkpoints_bucket_prefix}-{self.environment}/{source}/"

    def full_table_name(self, schema: str, table: str) -> str:
        """Fully qualified Unity Catalog table name: catalog.schema.table."""
        return f"{self.catalog_name}.{schema}.{table}"


@lru_cache(maxsize=1)
def get_config() -> Config:
    """Return a singleton Config instance resolved from environment variables.

    Environment variables:
        ENVIRONMENT              Deployment environment (dev, stg, prod). Default: dev.
        CATALOG_NAME             Unity Catalog catalog name. Default: matches ENVIRONMENT.
        PROJECT                  Project name. Default: jira-dbx-claude.
        AWS_REGION               AWS region. Default: us-east-1.
        RAW_BUCKET_PREFIX        S3 bucket prefix for raw data. Default: {PROJECT}-raw.
        CHECKPOINTS_BUCKET_PREFIX S3 bucket prefix for checkpoints. Default: {PROJECT}-checkpoints.
    """
    project = os.getenv("PROJECT", "jira-dbx-claude")
    environment = os.getenv("ENVIRONMENT", "dev")

    return Config(
        environment=environment,
        catalog_name=os.getenv("CATALOG_NAME", environment),
        project=project,
        aws_region=os.getenv("AWS_REGION", "us-east-1"),
        raw_bucket_prefix=os.getenv("RAW_BUCKET_PREFIX", f"{project}-raw"),
        checkpoints_bucket_prefix=os.getenv("CHECKPOINTS_BUCKET_PREFIX", f"{project}-checkpoints"),
    )
