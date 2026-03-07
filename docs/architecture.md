# Architecture

## Overview

`jira-dbx-claude` is an AI-assisted data engineering monorepo that implements a fully automated workflow from Jira ticket creation to production deployment on Databricks (AWS).

```
Jira Ticket
    ↓  (Claude reads via MCP)
Feature Branch Created
    ↓  (Claude implements + tests)
Pull Request to develop
    ↓  (GitHub Actions CI: lint, test, validate)
Code Review + Merge
    ↓  (cd-dev.yml triggers automatically)
Dev Environment Deploy
    ↓  (PR to staging → cd-stg.yml)
Staging Environment Deploy
    ↓  (PR to main → manual approval gate → cd-prod.yml)
Production Deploy
```

## Component Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        AWS Account                               │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Databricks Account                     │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │   │
│  │  │ dev workspace│  │ stg workspace│  │ prod workspace  │  │   │
│  │  │             │  │             │  │                 │  │   │
│  │  │  dev catalog│  │  stg catalog│  │  prod catalog   │  │   │
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  │   │
│  │                                                            │   │
│  │  Unity Catalog Metastore (us-east-1)                      │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
│  S3 Buckets: raw-dev, raw-stg, raw-prod                         │
│  S3 Buckets: checkpoints-dev, checkpoints-stg, checkpoints-prod │
│  S3 Bucket:  unity-catalog-root                                  │
│  S3 Bucket:  terraform-state                                     │
│  DynamoDB:   terraform-locks                                     │
└─────────────────────────────────────────────────────────────────┘
```

## Medallion Architecture

```
External Sources
     ↓
Bronze (raw_*)     — append-only, no transformation, DLT streaming
     ↓
Silver (clean_*)   — validated, deduplicated, typed, DLT streaming
     ↓
Gold (agg_*)       — aggregated, business-ready, DLT batch or streaming
```

Each layer maps to a catalog schema: `{env}.bronze`, `{env}.silver`, `{env}.gold`.

## Infrastructure Layers

### Terraform: AWS Layer
Manages: VPC, subnets, security groups, S3 buckets, IAM roles, KMS keys, Databricks workspace provisioning.

### Terraform: Databricks Layer
Manages: Unity Catalog metastore, catalogs, schemas, groups, grants, external locations, storage credentials.

### DAB (Databricks Asset Bundles)
Manages: DLT pipelines, Databricks jobs, cluster configurations per environment.

### Why separate Terraform state files?
- Different providers (AWS vs Databricks) require different auth
- Different change frequency (infra changes rarely, governance changes more often)
- Blast radius isolation: a Databricks error can't corrupt AWS infra state

## See Also

- [ADR 001: Monorepo Structure](adr/001-monorepo-structure.md)
- [ADR 002: DAB vs Terraform for workloads](adr/002-dab-vs-terraform.md)
- [ADR 003: Branching Strategy](adr/003-branching-strategy.md)
- [Databricks Governance](databricks-governance.md)
- [Jira Workflow](jira-workflow.md)
- [Onboarding](onboarding.md)
