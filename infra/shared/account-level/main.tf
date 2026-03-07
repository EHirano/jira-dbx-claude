# account-level/main.tf — Databricks account-level metastore setup
# Applied once; manages the metastore and workspace assignments

terraform {
  required_version = ">= 1.7"
  required_providers {
    databricks = { source = "databricks/databricks", version = "~> 1.40" }
    aws        = { source = "hashicorp/aws",          version = "~> 5.0"  }
  }
  backend "s3" {
    bucket         = "jira-dbx-claude-terraform-state"
    key            = "shared/account-level/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "jira-dbx-claude-terraform-locks"
    encrypt        = true
  }
}

provider "databricks" {
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
}

resource "databricks_metastore" "main" {
  name          = "${var.project}-metastore-${var.aws_region}"
  storage_root  = "s3://${var.unity_catalog_root_bucket}/"
  owner         = var.metastore_owner
  region        = var.aws_region
  force_destroy = false
}

resource "databricks_metastore_assignment" "dev" {
  metastore_id = databricks_metastore.main.id
  workspace_id = var.dev_workspace_id
}

resource "databricks_metastore_assignment" "stg" {
  metastore_id = databricks_metastore.main.id
  workspace_id = var.stg_workspace_id
}

resource "databricks_metastore_assignment" "prod" {
  metastore_id = databricks_metastore.main.id
  workspace_id = var.prod_workspace_id
}
