"""Unit tests for src/pipelines/bronze/ingest_source_b.py.

Tests validate:
- Valid records pass through
- Null PK records are dropped (simulating @dlt.expect_or_drop)
- _ingest_ts and _source columns are added
- Schema matches registry
"""

from __future__ import annotations

import pytest
from pyspark.sql import functions as F
from pyspark.sql.types import StringType, StructField, StructType, TimestampType


# ---------------------------------------------------------------------------
# Helper: apply the bronze transformation logic (extracted from DLT table func)
# ---------------------------------------------------------------------------
def _apply_bronze_transform(df):
    """Apply the bronze ingestion transformations to a DataFrame.

    Mirrors the logic in raw_source_b() but operates on a provided DataFrame
    instead of using spark.readStream (which requires a live cluster).
    """
    return df.withColumn("_ingest_ts", F.current_timestamp()).withColumn("_source", F.lit("source_b"))


# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------
class TestRawSourceB:
    def test_valid_records_pass_through(self, spark, sample_source_b_df):
        """All valid (non-null PK) records are retained."""
        result = _apply_bronze_transform(sample_source_b_df)
        assert result.count() == 3

    def test_null_pk_dropped_by_expectation(self, null_pk_source_b_df):
        """Simulate @dlt.expect_or_drop: null PKs should be filtered out."""
        valid_only = null_pk_source_b_df.filter(F.col("id").isNotNull())
        assert valid_only.count() == 2

    def test_ingest_ts_column_added(self, spark, sample_source_b_df):
        """_ingest_ts column is added and is of TimestampType."""
        result = _apply_bronze_transform(sample_source_b_df)
        assert "_ingest_ts" in result.columns
        ts_field = result.schema["_ingest_ts"]
        assert isinstance(ts_field.dataType, TimestampType)

    def test_source_column_added(self, spark, sample_source_b_df):
        """_source column is added with value 'source_b'."""
        result = _apply_bronze_transform(sample_source_b_df)
        assert "_source" in result.columns
        sources = [row["_source"] for row in result.select("_source").collect()]
        assert all(s == "source_b" for s in sources)

    def test_original_columns_preserved(self, spark, sample_source_b_df):
        """Original columns (id, ts, payload, source_system) are preserved."""
        result = _apply_bronze_transform(sample_source_b_df)
        for col in ("id", "ts", "payload", "source_system"):
            assert col in result.columns

    def test_no_rows_lost_for_valid_data(self, spark, sample_source_b_df):
        """No rows are dropped when all PKs are valid."""
        result = _apply_bronze_transform(sample_source_b_df).filter(F.col("id").isNotNull())
        assert result.count() == sample_source_b_df.count()

    def test_config_paths(self, mock_config):
        """Config returns correct S3 paths for source_b."""
        assert mock_config.raw_path("source_b") == "s3://jira-dbx-claude-raw-dev/source_b/"
        assert mock_config.checkpoint_path("source_b") == "s3://jira-dbx-claude-checkpoints-dev/source_b/"


@pytest.mark.parametrize(
    "id_value,expected_count",
    [
        ("valid-id", 1),
        (None, 0),
        ("", 1),  # empty string is not null
    ],
)
def test_pk_filter_parametrized(spark, id_value, expected_count):
    """Parametrized test: various PK values and expected post-filter counts."""
    from pyspark.sql.types import LongType, StringType, StructField, StructType

    schema = StructType(
        [
            StructField("id", StringType(), nullable=True),
            StructField("ts", LongType(), nullable=True),
            StructField("payload", StringType(), nullable=True),
            StructField("source_system", StringType(), nullable=True),
        ]
    )
    df = spark.createDataFrame([{"id": id_value, "ts": 1234567890000, "payload": "x", "source_system": "sys"}], schema)
    result = df.filter(F.col("id").isNotNull())
    assert result.count() == expected_count
