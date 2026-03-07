# Databricks Governance

## Unity Catalog Structure

### Metastore
One metastore per AWS region, shared across all workspaces:

```
Metastore: <project>-metastore-us-east-1
  S3 root: s3://<project>-unity-catalog-root/
  Workspaces: dev, stg, prod (all assigned to this metastore)
```

### Catalog Hierarchy

```
Metastore
├── dev
│   ├── bronze    (raw ingestion tables)
│   ├── silver    (cleansed/validated tables)
│   ├── gold      (aggregated/mart tables)
│   └── sandbox   (exploratory, dev-only)
├── stg
│   ├── bronze
│   ├── silver
│   └── gold
└── prod
    ├── bronze
    ├── silver
    └── gold
```

## Access Control

### Groups

| Group | Description |
|---|---|
| `admins` | Platform team, ALL PRIVILEGES on all envs |
| `data-engineers` | Full access to dev/stg, read-only prod |
| `data-analysts` | SELECT on gold (and silver in stg/prod) |
| `pipeline-svc-dev` | Service principal for dev pipelines |
| `pipeline-svc-stg` | Service principal for stg pipelines |
| `pipeline-svc-prod` | Service principal for prod pipelines |

### Grant Matrix

| Group | dev | stg | prod |
|---|---|---|---|
| `admins` | ALL PRIVILEGES | ALL PRIVILEGES | ALL PRIVILEGES |
| `data-engineers` | USE CATALOG, CREATE SCHEMA, MODIFY | USE CATALOG, CREATE SCHEMA, MODIFY | USE CATALOG, SELECT |
| `data-analysts` | SELECT on gold | SELECT on silver + gold | SELECT on gold |
| `pipeline-svc-{env}` | USE, CREATE, MODIFY (own env only) | same | same |

### Principle of Least Privilege
- Service principals have access only to their own environment's catalog
- `data-engineers` cannot modify prod — read-only SELECT only
- Production changes go through CI/CD pipeline service principals only

## External Locations

External locations link Unity Catalog to S3 buckets via storage credentials (IAM roles):

| External Location | S3 Path | Used For |
|---|---|---|
| `raw-ingest-dev` | `s3://<project>-raw-dev/` | Dev raw data landing zone |
| `raw-ingest-stg` | `s3://<project>-raw-stg/` | Stg raw data landing zone |
| `raw-ingest-prod` | `s3://<project>-raw-prod/` | Prod raw data landing zone |
| `checkpoints-dev` | `s3://<project>-checkpoints-dev/` | DLT streaming checkpoints |
| `checkpoints-stg` | `s3://<project>-checkpoints-stg/` | DLT streaming checkpoints |
| `checkpoints-prod` | `s3://<project>-checkpoints-prod/` | DLT streaming checkpoints |

### Storage Credentials
IAM roles configured with Unity Catalog assume-role trust relationship.
Managed in `terraform/modules/databricks/external-locations/`.

## Table Naming Convention

```
{catalog}.{schema}.{prefix}_{source_name}
```

Examples:
- `dev.bronze.raw_source_a`
- `stg.silver.clean_source_a`
- `prod.gold.agg_daily_revenue`

## Data Quality Expectations

### Bronze Layer
- `@dlt.expect_or_drop("valid_pk", "id IS NOT NULL")` — hard constraint
- `@dlt.expect("valid_ts", "event_ts IS NOT NULL")` — soft warning

### Silver Layer
- Schema enforcement: explicit StructType defined
- `@dlt.expect_or_drop` for business-critical constraints
- Quarantine table for failed rows

### Gold Layer
- Aggregations validated with `@dlt.expect` (warning only — don't drop aggregated rows)

## Cluster Policies

Managed in `terraform/modules/databricks/cluster-policies/`:

- `pipeline-policy` — DLT pipeline clusters (auto-scaling, spot instances in dev/stg)
- `job-policy` — Databricks job clusters
- `interactive-policy` — User interactive clusters (size limits, auto-termination)

## Adding a New Source

1. Create Jira ticket with Technical Context filled in
2. `/jira-implement PROJ-XXX` — Claude creates the Bronze DLT table
3. Terraform PR to add external location (if new S3 bucket needed)
4. PR review + merge to develop
5. Deployed to dev by `cd-dev.yml`
6. Verify table in Unity Catalog Explorer
