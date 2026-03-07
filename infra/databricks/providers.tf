# infra/databricks/providers.tf

terraform {
  required_version = ">= 1.7"
  required_providers {
    databricks = { source = "databricks/databricks", version = "~> 1.40" }
  }
  backend "s3" {} # empty; filled at init time via -backend-config
}

provider "databricks" {
  host  = var.databricks_host
  token = var.databricks_token
}
