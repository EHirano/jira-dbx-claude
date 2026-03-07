# infra/aws/providers.tf

terraform {
  required_version = ">= 1.7"
  required_providers {
    aws        = { source = "hashicorp/aws",         version = "~> 5.0" }
    databricks = { source = "databricks/databricks", version = "~> 1.40" }
  }
  backend "s3" {} # empty; filled at init time via -backend-config
}

provider "aws" {
  region = var.aws_region
  default_tags { tags = local.common_tags }
}

provider "databricks" {
  alias      = "mws"
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
}
