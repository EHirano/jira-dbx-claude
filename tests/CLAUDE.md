# CLAUDE.md — tests/

## Overview

```
tests/
├── unit/                     No Spark needed; mock dlt and spark
│   ├── conftest.py            Shared fixtures (mock_config, mock_spark, etc.)
│   └── pipelines/
│       ├── bronze/            Tests for src/pipelines/bronze/*.py
│       ├── silver/            Tests for src/pipelines/silver/*.py
│       └── gold/              Tests for src/pipelines/gold/*.py
├── integration/               Requires live dev workspace (run manually or in CI)
└── fixtures/
    ├── sample_data/           Small JSON/CSV/Parquet files for unit tests
    └── schemas/               Schema files used in fixtures
```

## How to Run Tests

```bash
# Unit tests only (recommended for local dev — no Spark/Databricks needed)
pytest tests/unit/ -v --cov=src --cov-report=term-missing

# Coverage gate (must be ≥80%)
pytest tests/unit/ --cov=src --cov-fail-under=80

# Single file
pytest tests/unit/pipelines/bronze/test_ingest_source_b.py -v
```

## Writing Unit Tests

### 1. Mock the DLT module
DLT is only available inside a Databricks pipeline runtime. For unit tests, mock it:

```python
# In conftest.py or at top of test file:
import sys
from unittest.mock import MagicMock

# Mock dlt before importing the pipeline module
sys.modules["dlt"] = MagicMock()
```

### 2. Use the mock_config fixture
```python
def test_something(mock_config):
    # mock_config is a Config with environment="dev", catalog_name="dev"
    # It's already patched via monkeypatch in conftest.py
    ...
```

### 3. Use spark fixture (pyspark local mode)
```python
def test_transformation(spark, sample_source_b_df):
    result = apply_my_transform(sample_source_b_df)
    assert result.count() == 3
```

### 4. Test structure for bronze tables
```python
def test_valid_records_are_retained(spark, sample_source_b_df):
    """Valid records with non-null id pass through."""
    result = apply_bronze_transform(sample_source_b_df.filter("id IS NOT NULL"))
    assert result.count() == 3

def test_null_pk_records_are_dropped(spark, null_pk_df):
    """Records with null id are dropped by @dlt.expect_or_drop."""
    valid = null_pk_df.filter("id IS NOT NULL")
    assert valid.count() == 2  # 1 null out of 3

def test_schema_matches_registry(spark, sample_source_b_df):
    """Output schema matches schema_registry definition."""
    from src.shared.schema_registry import RAW_SOURCE_B_SCHEMA
    result = apply_bronze_transform(sample_source_b_df)
    assert result.schema == RAW_SOURCE_B_SCHEMA
```

### 5. Parametrize edge cases
```python
@pytest.mark.parametrize("ts_value,expected", [
    (1_700_000_000_000, "2023-11-14"),
    (0, "1970-01-01"),
    (None, None),
])
def test_timestamp_conversion(spark, ts_value, expected):
    ...
```

## Coverage Minimum: 80%

The `pyproject.toml` enforces `--cov-fail-under=80`. If you add a new pipeline file, you must add corresponding tests. Claude must never create a pipeline file without an accompanying test file.

## What NOT to Test

- Don't test Spark internals (sorting, joins) — test your transformation logic
- Don't test DLT framework behavior — test the DataFrame transformation functions
- Don't write integration tests in `tests/unit/` — they belong in `tests/integration/`
