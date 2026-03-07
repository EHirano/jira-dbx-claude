# ADR 002: DAB vs Terraform for Workload Management

**Status:** Accepted
**Date:** 2026-03-07

## Context

Databricks workloads (jobs, DLT pipelines) can be managed either via:
- **Terraform** using the Databricks Terraform provider (`databricks_pipeline`, `databricks_job`)
- **Databricks Asset Bundles (DAB)** using `databricks bundle deploy`

## Decision

Use **DAB for workloads** (jobs, pipelines), **Terraform for governance** (catalogs, schemas, grants, external locations, cluster policies).

## Rationale

### DAB Advantages for Workloads

1. **`bundle validate`** — schema-validated YAML catches errors before deploy, and runs without a live Databricks connection
2. **`bundle run`** — trigger a pipeline or job run directly from CLI for smoke testing
3. **DLT development mode** — `mode: development` clones pipelines into dev-prefixed copies, preventing interference with prod pipelines
4. **Built-in multi-target support** — `targets:` block with variable overrides per environment
5. **`bundle.git.branch`** auto-injects the current branch into job/pipeline tags for traceability

### Terraform Advantages for Governance

1. **State management** — Unity Catalog changes (grants, external locations) need careful state tracking
2. **Cross-resource dependencies** — IAM roles → S3 buckets → external locations chain requires Terraform dependency graph
3. **Drift detection** — `terraform plan` shows governance drift clearly
4. **One-time bootstrap** — metastore, account-level settings benefit from Terraform's idempotent apply

## Consequences

- Clear boundary: if it's a *workload* (runs code), it's in `bundles/`. If it's *governance* (access, structure), it's in `terraform/databricks/`.
- Two separate deployment steps in CD workflows: Terraform apply → DAB deploy
- DAB YAML references Terraform outputs via variables (e.g., catalog name, workspace URL)
