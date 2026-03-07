# databricks-workspace/main.tf — Databricks E2 workspace on AWS

terraform {
  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.40"
    }
  }
}

resource "databricks_mws_credentials" "workspace" {
  account_id       = var.databricks_account_id
  credentials_name = "${var.project}-${var.environment}-credentials"
  role_arn         = var.cross_account_role_arn
}

resource "databricks_mws_storage_configurations" "workspace" {
  account_id                 = var.databricks_account_id
  storage_configuration_name = "${var.project}-${var.environment}-storage"
  bucket_name                = var.workspace_bucket_name
}

resource "databricks_mws_networks" "workspace" {
  account_id         = var.databricks_account_id
  network_name       = "${var.project}-${var.environment}-network"
  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [var.security_group_id]
}

resource "databricks_mws_workspaces" "workspace" {
  account_id     = var.databricks_account_id
  workspace_name = "${var.project}-${var.environment}"
  aws_region     = var.aws_region

  credentials_id           = databricks_mws_credentials.workspace.credentials_id
  storage_configuration_id = databricks_mws_storage_configurations.workspace.storage_configuration_id
  network_id               = databricks_mws_networks.workspace.network_id

  token {}
}
