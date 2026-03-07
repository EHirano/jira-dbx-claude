"""Shared pytest fixtures for unit tests.

Provides:
- spark: local PySpark session (no Databricks runtime needed)
- mock_config: patched Config with dev defaults
- sample_source_b_df: sample Bronze Source B DataFrame
- null_pk_source_b_df: Source B DataFrame with some null PKs
"""

from __future__ import annotations

import sys
from datetime import datetime
from typing import Generator
from unittest.mock import MagicMock

import pytest

# ---------------------------------------------------------------------------
# Mock dlt BEFORE any src imports — DLT is only available in Databricks runtime
# ---------------------------------------------------------------------------
_dlt_mock = MagicMock()
_dlt_mock.table = lambda *args, **kwargs: (lambda f: f)
_dlt_mock.expect = lambda *args, **kwargs: (lambda f: f)
_dlt_mock.expect_or_drop = lambda *args, **kwargs: (lambda f: f)
sys.modules["dlt"] = _dlt_mock


# ---------------------------------------------------------------------------
# PySpark local session
# ---------------------------------------------------------------------------
@pytest.fixture(scope="session")
def spark():
    """Create a local SparkSession for unit tests.

    Uses local[1] for deterministic, single-threaded execution.
    """
    from pyspark.sql import SparkSession

    session = (
        SparkSession.builder.master("local[1]")
        .appName("jira-dbx-claude-unit-tests")
        .config("spark.sql.shuffle.partitions", "1")
        .config("spark.default.parallelism", "1")
        .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension")
        .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog")
        .getOrCreate()
    )
    session.sparkContext.setLogLevel("ERROR")
    yield session
    session.stop()


# ---------------------------------------------------------------------------
# Config mock
# ---------------------------------------------------------------------------
@pytest.fixture
def mock_config(monkeypatch):
    """Patch get_config() to return a deterministic dev Config."""
    from src.shared.config import Config, get_config

    cfg = Config(
        environment="dev",
        catalog_name="dev",
        project="jira-dbx-claude",
        aws_region="us-east-1",
        raw_bucket_prefix="jira-dbx-claude-raw",
        checkpoints_bucket_prefix="jira-dbx-claude-checkpoints",
    )

    # Clear the lru_cache so monkeypatch takes effect
    get_config.cache_clear()
    monkeypatch.setenv("ENVIRONMENT", "dev")
    monkeypatch.setenv("CATALOG_NAME", "dev")
    monkeypatch.setenv("PROJECT", "jira-dbx-claude")
    return cfg


# ---------------------------------------------------------------------------
# Sample DataFrames
# ---------------------------------------------------------------------------
@pytest.fixture
def sample_source_b_rows():
    return [
        {"id": "abc-1", "ts": 1_700_000_000_000, "payload": '{"key": "val1"}', "source_system": "sys_a"},
        {"id": "abc-2", "ts": 1_700_001_000_000, "payload": '{"key": "val2"}', "source_system": "sys_a"},
        {"id": "abc-3", "ts": 1_700_002_000_000, "payload": '{"key": "val3"}', "source_system": "sys_b"},
    ]


@pytest.fixture
def sample_source_b_df(spark, sample_source_b_rows):
    """Source B DataFrame with valid records (all PKs non-null)."""
    from pyspark.sql.types import LongType, StringType, StructField, StructType

    schema = StructType(
        [
            StructField("id", StringType(), nullable=True),
            StructField("ts", LongType(), nullable=True),
            StructField("payload", StringType(), nullable=True),
            StructField("source_system", StringType(), nullable=True),
        ]
    )
    return spark.createDataFrame(sample_source_b_rows, schema=schema)


@pytest.fixture
def null_pk_source_b_df(spark):
    """Source B DataFrame with one null PK record."""
    from pyspark.sql.types import LongType, StringType, StructField, StructType

    schema = StructType(
        [
            StructField("id", StringType(), nullable=True),
            StructField("ts", LongType(), nullable=True),
            StructField("payload", StringType(), nullable=True),
            StructField("source_system", StringType(), nullable=True),
        ]
    )
    rows = [
        {"id": "abc-1", "ts": 1_700_000_000_000, "payload": None, "source_system": "sys_a"},
        {"id": None, "ts": 1_700_001_000_000, "payload": None, "source_system": "sys_a"},  # null PK
        {"id": "abc-3", "ts": 1_700_002_000_000, "payload": None, "source_system": "sys_b"},
    ]
    return spark.createDataFrame(rows, schema=schema)
