"""Silver layer: cleansed and validated data from Source B.

Reads from the Bronze raw_source_b table, applies:
  - Schema enforcement
  - Timestamp conversion (Unix epoch ms → TimestampType)
  - Null and range validations
  - Rescued data filtering
"""

import dlt
from pyspark.sql import functions as F
from pyspark.sql.types import TimestampType

from src.shared.config import get_config
from src.shared.logger import get_logger
from src.shared.schema_registry import CLEAN_SOURCE_B_SCHEMA

logger = get_logger(__name__)
config = get_config()


@dlt.table(
    name="clean_source_b",
    comment="Silver: cleansed and validated Source B records",
    table_properties={
        "quality": "silver",
        "pipelines.autoOptimize.managed": "true",
    },
    schema=CLEAN_SOURCE_B_SCHEMA,
)
@dlt.expect_or_drop("valid_pk", "id IS NOT NULL")
@dlt.expect("valid_ts", "event_ts IS NOT NULL")
def clean_source_b() -> "pyspark.sql.DataFrame":  # noqa: F821
    """Cleanse and validate Source B records from the bronze layer.

    Returns
    -------
    pyspark.sql.DataFrame
        Streaming DataFrame of clean Source B records.
    """
    logger.info("Starting clean_source_b transformation", extra={"env": config.environment})

    return (
        dlt.read_stream("raw_source_b")
        .filter(F.col("_rescued_data").isNull())  # drop unparseable rows
        .withColumn("event_ts", (F.col("ts") / 1000).cast(TimestampType()))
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
