# CLAUDE.md — jira-dbx-claude

## Project Overview

AI-assisted data engineering monorepo integrating Jira → Claude → Databricks on AWS.

**Stack:** Python 3.11 · Databricks Asset Bundles (DAB) · Delta Live Tables (DLT) · Terraform · GitHub Actions · Unity Catalog

**Environments:** dev · stg · prod (each has its own Databricks workspace + AWS infra)

---

## Repository Structure

```
.claude/          Claude settings, MCP config, slash commands
.github/          GitHub Actions workflows and PR templates
bundles/          Databricks Asset Bundles (jobs, DLT pipelines)
docs/             Architecture docs, ADRs, onboarding guides
scripts/          Developer utility scripts
src/              Python source code (DLT tables, job entry points, shared libs)
infra/            AWS infra + Databricks governance (Unity Catalog) — Terraform
tests/            Unit and integration tests
```

See `docs/architecture.md` for the full design.

---

## Workflow: Implementing a Jira Ticket

Use the `/jira-implement PROJ-XXX` command. Claude will:

1. Read the Jira ticket (via MCP) — description, acceptance criteria, implementation notes
2. Create branch `feature/PROJ-XXX-<short-desc>` from `develop`
3. Implement following existing patterns in `src/`
4. Write unit tests achieving ≥80% coverage
5. Run validation: `ruff check src/`, `pytest tests/unit/`, `databricks bundle validate --target dev`
6. Commit: `PROJ-XXX: <imperative description>`
7. Open PR to `develop` using `.github/PULL_REQUEST_TEMPLATE.md`

---

## Code Conventions

### Python
- **Formatter:** black (120 char line length)
- **Linter:** ruff (E, F, I, N, W, UP rules)
- **Imports:** stdlib → third-party → first-party (`src.*`), sorted by ruff/isort
- **Type hints:** required on all public functions
- **Docstrings:** NumPy style for modules and public functions
- **Config:** always use `src.shared.config.get_config()` — never hardcode env/catalog names
- **Logging:** always use `src.shared.logger.get_logger(__name__)` — never use `print()`

### DLT Table Pattern (reference: `src/pipelines/bronze/ingest_source_b.py`)

```python
import dlt
from pyspark.sql import functions as F
from pyspark.sql.types import StructType, StructField, StringType, TimestampType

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

### DLT Quarantine Pattern
Use `@dlt.expect_or_drop` for hard constraints and `@dlt.expect` for soft warnings.
For quarantine tables, use a separate `@dlt.table` that reads the source and filters for failures.

### Terraform
- See `infra/CLAUDE.md` for module conventions and local workflow
- Never run `terraform apply` — CI/CD handles all applies

### DAB (Databricks Asset Bundles)
- See `bundles/CLAUDE.md` for YAML conventions
- Never run `databricks bundle deploy` — CI/CD handles all deploys

---

## Branching Strategy

```
main       ← production (protected, 2 approvals, manual gate)
staging    ← staging env (protected, 1 approval)
develop    ← integration (protected, 1 approval)
feature/PROJ-XXX-desc   ← Claude creates from develop
fix/PROJ-XXX-desc
hotfix/PROJ-XXX-desc    ← from main (emergencies only)
```

**PR title must include Jira key:** `PROJ-123: Short description`

---

## What Claude MUST NEVER Do

- Run `terraform apply` or `terraform destroy`
- Run `databricks bundle deploy`
- Run `git push --force`
- Run `rm -rf` on project directories
- Hardcode secrets, tokens, or passwords in any file
- Commit to `main`, `staging`, or `develop` directly
- Modify `.github/workflows/` without explicit user instruction
- Access or modify `infra/` prod configs without explicit user instruction

---

## Validation Commands (safe to run)

```bash
# Python
ruff check src/ tests/
pytest tests/unit/ -v --cov=src --cov-report=term-missing

# Terraform
terraform fmt -check -recursive infra/
terraform validate   # run inside infra/aws or infra/databricks

# DAB
databricks bundle validate --target dev

# All at once
./scripts/validate_all.sh
```

---

## Secrets Management

- Databricks secrets: `databricks.secrets.get("<scope>", "<key>")`
- Local dev: use `.env` file (never commit) — loaded via `python-dotenv` in `src/shared/config.py`
- CI/CD: GitHub Environment Secrets injected as env vars (`TF_VAR_*` for Terraform)
- Never put secrets in `infra/**/env/*.tfvars`, `databricks.yml`, or any Python file

---

## Unity Catalog Naming

| Layer | Catalog | Schema | Table prefix |
|---|---|---|---|
| Bronze | `{env}` | `bronze` | `raw_*` |
| Silver | `{env}` | `silver` | `clean_*` |
| Gold | `{env}` | `gold` | `agg_*` or domain name |

`{env}` is always one of: `dev`, `stg`, `prod` — sourced from `config.catalog_name`.
