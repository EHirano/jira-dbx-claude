# CLAUDE.md — infra/

## Overview

Terraform manages two layers per environment using a single-root-per-domain pattern:

1. **AWS layer** (`infra/aws/`) — VPC, S3, IAM, KMS, Databricks workspace
2. **Databricks layer** (`infra/databricks/`) — Unity Catalog, schemas, grants, external locations

Environment configuration is injected at `terraform init` and `terraform plan/apply` time via partial backend config and var-files — no per-environment directories needed.

## Module Structure

```
modules/
├── aws/
│   ├── networking/          VPC, subnets, security groups for Databricks
│   ├── s3/                  Data lake S3 buckets
│   ├── iam/                 IAM roles, instance profiles
│   ├── kms/                 KMS keys for encryption at rest
│   └── databricks-workspace/  Workspace provisioning (E2 deployment)
└── databricks/
    ├── unity-catalog/       Metastore, catalogs, schemas
    ├── access-control/      Groups, grants, permissions
    ├── cluster-policies/    Job and interactive cluster policies
    ├── external-locations/  S3-backed external locations
    └── compute/             SQL warehouses, shared clusters
```

## How Environment Config Works

Each root has an empty `backend "s3" {}` block filled at init time via `-backend-config`:

```bash
cd infra/aws

# Init + plan for dev
terraform init -backend-config=env/dev.backend.hcl -reconfigure
terraform plan -var-file=env/dev.tfvars

# Switch to prod (always -reconfigure when switching envs)
terraform init -backend-config=env/prod.backend.hcl -reconfigure
terraform plan -var-file=env/prod.tfvars
```

`-reconfigure` is required when switching environments to reinitialize the backend without state migration.

## State Keys

| Domain     | Environment | S3 Key                           |
|------------|-------------|----------------------------------|
| aws        | dev         | `dev/aws/terraform.tfstate`      |
| aws        | stg         | `stg/aws/terraform.tfstate`      |
| aws        | prod        | `prod/aws/terraform.tfstate`     |
| databricks | dev         | `dev/databricks/terraform.tfstate` |
| databricks | stg         | `stg/databricks/terraform.tfstate` |
| databricks | prod        | `prod/databricks/terraform.tfstate` |

## Dependency Chain (always apply in this order)

```
shared/state-backend   → apply once manually (bootstrap)
shared/account-level   → Databricks account metastore
infra/aws              → VPC, S3, IAM, workspace
infra/databricks       → catalogs, grants, ext locations
```

## How to Add a New Module

1. Create directory under `modules/aws/` or `modules/databricks/`
2. Add `main.tf`, `variables.tf`, `outputs.tf`
3. Reference it from `infra/aws/main.tf` or `infra/databricks/main.tf`
4. Run `terraform validate` to check syntax
5. CI runs `terraform plan` automatically on PRs

## Commands Claude Can Run

```bash
terraform fmt -check -recursive infra/
terraform validate    # run inside infra/aws or infra/databricks
terraform plan -var-file=env/dev.tfvars
```

## Commands Claude Must NEVER Run

```bash
terraform apply
terraform destroy
terraform state rm
terraform import     # ask the user first
```

## Secrets / Variables

- Non-sensitive env values: `infra/{layer}/env/{env}.tfvars`
- Secrets: injected as `TF_VAR_*` from GitHub Secrets — NEVER in `.tfvars`
- All resources must have tags: `project`, `environment`, `managed_by=terraform`

## Provider Versions (pinned)

```hcl
required_providers {
  aws        = { source = "hashicorp/aws",         version = "~> 5.0" }
  databricks = { source = "databricks/databricks", version = "~> 1.40" }
}
required_version = ">= 1.7"
```
