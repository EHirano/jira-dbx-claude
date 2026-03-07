"""Bronze layer: raw ingestion from Source B.

This file is the canonical pattern for new bronze ingestion tables.
When implementing a new source, copy this file and replace:
  - "source_b" / "Source B" with your source name
  - RAW_SOURCE_B_SCHEMA with your source schema (defined in schema_registry.py)
  - cloudFiles.format with your file format (json, csv, parquet, etc.)
  - The @dlt.expect_or_drop constraints with your PK/quality constraints
"""

import dlt
from pyspark.sql import functions as F

from src.shared.config import get_config
from src.shared.logger import get_logger
from src.shared.schema_registry import RAW_SOURCE_B_SCHEMA

logger = get_logger(__name__)
config = get_config()


@dlt.table(
    name="raw_source_b",
    comment="Bronze: raw ingestion from Source B (append-only)",
    table_properties={
        "quality": "bronze",
        "pipelines.autoOptimize.managed": "true",
        "delta.autoOptimize.optimizeWrite": "true",
    },
    schema=RAW_SOURCE_B_SCHEMA,
)
@dlt.expect_or_drop("valid_pk", "id IS NOT NULL")
def raw_source_b() -> "pyspark.sql.DataFrame":  # noqa: F821
    """Read streaming raw data from Source B landing zone.

    Returns
    -------
    pyspark.sql.DataFrame
        Streaming DataFrame of raw Source B records.
    """
    logger.info("Starting raw_source_b ingestion", extra={"source": "source_b", "env": config.environment})

    return (
        spark.readStream.format("cloudFiles")  # noqa: F821 (spark injected by DLT)
        .option("cloudFiles.format", "json")
        .option("cloudFiles.schemaLocation", config.checkpoint_path("source_b"))
        .option("cloudFiles.inferColumnTypes", "false")
        .schema(RAW_SOURCE_B_SCHEMA)
        .load(config.raw_path("source_b"))
        .withColumn("_ingest_ts", F.current_timestamp())
        .withColumn("_source", F.lit("source_b"))
    )
