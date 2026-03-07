"""Centralized schema registry for all pipeline source schemas.

Define schemas here and import them into pipeline files to ensure
consistent schema definitions across bronze, silver, and test layers.
"""

from __future__ import annotations

from pyspark.sql.types import (
    DoubleType,
    LongType,
    StringType,
    StructField,
    StructType,
    TimestampType,
)

# Bronze: raw_source_b — append-only raw schema from Source B
RAW_SOURCE_B_SCHEMA = StructType(
    [
        StructField("id", StringType(), nullable=False),
        StructField("ts", LongType(), nullable=True),  # Unix epoch milliseconds
        StructField("payload", StringType(), nullable=True),
        StructField("source_system", StringType(), nullable=True),
    ]
)

# Silver: clean_source_b — validated and typed schema
CLEAN_SOURCE_B_SCHEMA = StructType(
    [
        StructField("id", StringType(), nullable=False),
        StructField("event_ts", TimestampType(), nullable=False),
        StructField("payload", StringType(), nullable=True),
        StructField("source_system", StringType(), nullable=False),
        StructField("_ingest_ts", TimestampType(), nullable=False),
        StructField("_source", StringType(), nullable=False),
    ]
)

# Gold: agg_daily_summary schema
AGG_DAILY_SUMMARY_SCHEMA = StructType(
    [
        StructField("event_date", StringType(), nullable=False),
        StructField("source_system", StringType(), nullable=False),
        StructField("record_count", LongType(), nullable=False),
        StructField("_updated_ts", TimestampType(), nullable=False),
    ]
)

_SCHEMA_REGISTRY: dict[str, StructType] = {
    "raw_source_b": RAW_SOURCE_B_SCHEMA,
    "clean_source_b": CLEAN_SOURCE_B_SCHEMA,
    "agg_daily_summary": AGG_DAILY_SUMMARY_SCHEMA,
}


def get_schema(table_name: str) -> StructType:
    """Return the registered schema for a given table name.

    Parameters
    ----------
    table_name:
        The table name key, e.g. "raw_source_b".

    Returns
    -------
    StructType

    Raises
    ------
    KeyError
        If no schema is registered for the given table name.
    """
    if table_name not in _SCHEMA_REGISTRY:
        raise KeyError(f"No schema registered for table '{table_name}'. Available: {list(_SCHEMA_REGISTRY)}")
    return _SCHEMA_REGISTRY[table_name]
