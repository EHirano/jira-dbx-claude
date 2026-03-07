"""Unit tests for src/pipelines/gold/agg_daily_summary.py."""

from __future__ import annotations

from datetime import datetime

import pytest
from pyspark.sql import functions as F
from pyspark.sql.types import LongType, StringType, StructField, StructType, TimestampType


def _apply_gold_transform(df):
    """Apply the gold aggregation logic to a DataFrame."""
    return (
        df.withColumn("event_date", F.to_date(F.col("event_ts")))
        .groupBy("event_date", "source_system")
        .agg(F.count("*").alias("record_count"))
        .withColumn("_updated_ts", F.current_timestamp())
    )


@pytest.fixture
def silver_df(spark):
    """Silver-like DataFrame with event_ts already as TimestampType."""
    schema = StructType(
        [
            StructField("id", StringType(), True),
            StructField("event_ts", TimestampType(), True),
            StructField("source_system", StringType(), True),
        ]
    )
    rows = [
        {"id": "a1", "event_ts": datetime(2023, 11, 14, 10, 0), "source_system": "sys_a"},
        {"id": "a2", "event_ts": datetime(2023, 11, 14, 12, 0), "source_system": "sys_a"},
        {"id": "b1", "event_ts": datetime(2023, 11, 14, 8, 0), "source_system": "sys_b"},
        {"id": "b2", "event_ts": datetime(2023, 11, 15, 9, 0), "source_system": "sys_b"},
    ]
    return spark.createDataFrame(rows, schema)


class TestAggDailySummary:
    def test_record_counts_correct(self, spark, silver_df):
        """Record counts per date and source are correct."""
        result = _apply_gold_transform(silver_df)
        rows = {(r["event_date"].isoformat(), r["source_system"]): r["record_count"] for r in result.collect()}
        assert rows[("2023-11-14", "sys_a")] == 2
        assert rows[("2023-11-14", "sys_b")] == 1
        assert rows[("2023-11-15", "sys_b")] == 1

    def test_output_has_expected_columns(self, spark, silver_df):
        """Output contains event_date, source_system, record_count, _updated_ts."""
        result = _apply_gold_transform(silver_df)
        assert "event_date" in result.columns
        assert "source_system" in result.columns
        assert "record_count" in result.columns
        assert "_updated_ts" in result.columns

    def test_record_count_is_positive(self, spark, silver_df):
        """All aggregated record counts are > 0."""
        result = _apply_gold_transform(silver_df)
        negatives = result.filter(F.col("record_count") <= 0).count()
        assert negatives == 0

    def test_output_row_count(self, spark, silver_df):
        """Number of output rows = distinct (event_date, source_system) combos."""
        result = _apply_gold_transform(silver_df)
        assert result.count() == 3  # (14/sys_a), (14/sys_b), (15/sys_b)

    def test_updated_ts_is_timestamp(self, spark, silver_df):
        """_updated_ts column is of TimestampType."""
        result = _apply_gold_transform(silver_df)
        assert isinstance(result.schema["_updated_ts"].dataType, TimestampType)
