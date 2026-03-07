"""Unit tests for src/pipelines/silver/clean_source_b.py."""

from __future__ import annotations

import pytest
from pyspark.sql import functions as F
from pyspark.sql.types import TimestampType


def _apply_silver_transform(df):
    """Apply the silver transformation logic to a DataFrame.

    Mirrors clean_source_b() without DLT read_stream dependency.
    """
    return (
        df.withColumn("event_ts", (F.col("ts") / 1000).cast(TimestampType()))
        .withColumn("source_system", F.coalesce(F.col("source_system"), F.lit("unknown")))
        .select(
            F.col("id"),
            F.col("event_ts"),
            F.col("payload"),
            F.col("source_system"),
            F.col("_ingest_ts"),
            F.col("_source"),
        )
    )


@pytest.fixture
def bronze_with_metadata(spark, sample_source_b_df):
    """Bronze DataFrame with metadata columns (_ingest_ts, _source)."""
    return sample_source_b_df.withColumn("_ingest_ts", F.current_timestamp()).withColumn(
        "_source", F.lit("source_b")
    )


class TestCleanSourceB:
    def test_timestamp_conversion(self, spark, bronze_with_metadata):
        """ts (Unix epoch ms) is converted to event_ts (TimestampType)."""
        result = _apply_silver_transform(bronze_with_metadata)
        assert "event_ts" in result.columns
        assert isinstance(result.schema["event_ts"].dataType, TimestampType)

    def test_valid_records_retained(self, spark, bronze_with_metadata):
        """All valid records are retained after silver transformation."""
        result = _apply_silver_transform(bronze_with_metadata)
        assert result.count() == 3

    def test_null_source_system_defaults_to_unknown(self, spark):
        """Null source_system is replaced with 'unknown'."""
        from pyspark.sql.types import LongType, StringType, StructField, StructType

        schema = StructType(
            [
                StructField("id", StringType(), nullable=True),
                StructField("ts", LongType(), nullable=True),
                StructField("payload", StringType(), nullable=True),
                StructField("source_system", StringType(), nullable=True),
            ]
        )
        rows = [{"id": "x", "ts": 1_700_000_000_000, "payload": None, "source_system": None}]
        df = spark.createDataFrame(rows, schema).withColumn("_ingest_ts", F.current_timestamp()).withColumn(
            "_source", F.lit("source_b")
        )
        result = _apply_silver_transform(df)
        assert result.first()["source_system"] == "unknown"

    def test_output_columns_match_silver_schema(self, spark, bronze_with_metadata):
        """Output columns match the CLEAN_SOURCE_B_SCHEMA fields."""
        result = _apply_silver_transform(bronze_with_metadata)
        expected_columns = {"id", "event_ts", "payload", "source_system", "_ingest_ts", "_source"}
        assert set(result.columns) == expected_columns

    @pytest.mark.parametrize(
        "ts_ms,expected_year",
        [
            (1_700_000_000_000, 2023),
            (1_000_000_000_000, 2001),
        ],
    )
    def test_timestamp_conversion_parametrized(self, spark, ts_ms, expected_year):
        """Verify epoch ms to timestamp conversion for known values."""
        from pyspark.sql.types import LongType, StringType, StructField, StructType

        schema = StructType(
            [
                StructField("id", StringType(), True),
                StructField("ts", LongType(), True),
                StructField("payload", StringType(), True),
                StructField("source_system", StringType(), True),
            ]
        )
        df = (
            spark.createDataFrame([{"id": "x", "ts": ts_ms, "payload": None, "source_system": "s"}], schema)
            .withColumn("_ingest_ts", F.current_timestamp())
            .withColumn("_source", F.lit("source_b"))
        )
        result = _apply_silver_transform(df)
        row = result.first()
        assert row["event_ts"].year == expected_year
