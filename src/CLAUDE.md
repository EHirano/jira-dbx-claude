# CLAUDE.md — src/

## Overview

Python source code for DLT pipelines and Databricks jobs. All code follows the medallion architecture: Bronze → Silver → Gold.

```
src/
├── pipelines/
│   ├── bronze/    DLT tables: raw ingestion (streaming, append-only)
│   ├── silver/    DLT tables: cleansed and validated
│   └── gold/      DLT tables: aggregated, business-ready
├── jobs/
│   ├── orchestration/   Job entry points (invoked by DAB jobs)
│   └── utilities/       Notifications, helper functions for jobs
└── shared/
    ├── config.py          Env-aware config loader (use this everywhere)
    ├── logger.py          Structured logging (use this everywhere)
    ├── schema_registry.py Schema definitions for all sources
    └── utils/             Generic utilities
```

## Mandatory Patterns

### Config (always use this — never hardcode catalog/env names)
```python
from src.shared.config import get_config
config = get_config()

# Access env-aware values:
config.catalog_name        # "dev" | "stg" | "prod"
config.environment         # same
config.raw_path("source")  # s3://project-raw-{env}/source/
config.checkpoint_path("source")  # s3://project-checkpoints-{env}/source/
```

### Logger (always use this — never use print())
```python
from src.shared.logger import get_logger
logger = get_logger(__name__)

logger.info("Processing started", extra={"source": "source_a", "count": 100})
logger.error("Failed to read", extra={"error": str(e)})
```

### DLT Table (Bronze pattern — see ingest_source_b.py)
```python
import dlt
from pyspark.sql import functions as F
from src.shared.config import get_config
from src.shared.logger import get_logger

logger = get_logger(__name__)
config = get_config()

@dlt.table(
    name="raw_<source>",
    comment="Bronze: raw ingestion from <Source>",
    table_properties={"quality": "bronze", "pipelines.autoOptimize.managed": "true"},
)
@dlt.expect_or_drop("valid_pk", "id IS NOT NULL")
def raw_<source>():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "json")
        .option("cloudFiles.schemaLocation", config.checkpoint_path("<source>"))
        .load(config.raw_path("<source>"))
        .withColumn("_ingest_ts", F.current_timestamp())
        .withColumn("_source", F.lit("<source>"))
    )
```

### DLT Table (Silver pattern — see clean_source_b.py)
```python
@dlt.table(name="clean_<source>", comment="Silver: cleansed <Source>")
@dlt.expect_or_drop("valid_pk", "id IS NOT NULL")
@dlt.expect("valid_amount", "amount >= 0")
def clean_<source>():
    return (
        dlt.read_stream("raw_<source>")
        .filter(F.col("_rescued_data").isNull())
        .withColumn("event_ts", (F.col("ts") / 1000).cast(TimestampType()))
        .select(SILVER_SCHEMA)
    )
```

## File Naming Convention

| Layer | File pattern | Table name pattern |
|---|---|---|
| Bronze | `src/pipelines/bronze/ingest_{source}.py` | `raw_{source}` |
| Silver | `src/pipelines/silver/clean_{source}.py` | `clean_{source}` |
| Gold | `src/pipelines/gold/agg_{metric}.py` | `agg_{metric}` |

## Import Conventions

```python
# 1. stdlib
import os
from typing import Optional

# 2. third-party
import dlt
from pyspark.sql import functions as F
from pyspark.sql.types import StructType, StructField, StringType

# 3. first-party (always use full path from src/)
from src.shared.config import get_config
from src.shared.logger import get_logger
from src.shared.schema_registry import get_schema
```

## What Claude MUST NOT Do in src/

- Use `print()` — use `get_logger(__name__).info()`
- Hardcode catalog name, environment, or S3 paths
- Use `spark.sql("SELECT ...")` in DLT tables (use DLT APIs)
- Call `databricks.secrets` directly in module scope — call inside functions
- Import from `tests/` or `scripts/`
