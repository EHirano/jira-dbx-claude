"""Gold layer: daily summary aggregation.

Aggregates cleaned records by date and source system.
Reads from silver clean_source_b table.
"""

import dlt
from pyspark.sql import functions as F

from src.shared.config import get_config
from src.shared.logger import get_logger

logger = get_logger(__name__)
config = get_config()


@dlt.table(
    name="agg_daily_summary",
    comment="Gold: daily record count by source system",
    table_properties={
        "quality": "gold",
        "pipelines.autoOptimize.managed": "true",
    },
)
@dlt.expect("positive_count", "record_count > 0")
def agg_daily_summary() -> "pyspark.sql.DataFrame":  # noqa: F821
    """Aggregate daily record counts per source system.

    Returns
    -------
    pyspark.sql.DataFrame
        Batch DataFrame of daily aggregated counts.
    """
    logger.info("Starting agg_daily_summary aggregation", extra={"env": config.environment})

    return (
        dlt.read("clean_source_b")
        .withColumn("event_date", F.to_date(F.col("event_ts")))
        .groupBy("event_date", "source_system")
        .agg(F.count("*").alias("record_count"))
        .withColumn("_updated_ts", F.current_timestamp())
    )
