variable "project" {
  type    = string
  default = "jira-dbx-claude"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "databricks_account_id" {
  type      = string
  sensitive = true
}

variable "unity_catalog_root_bucket" {
  type = string
}

variable "metastore_owner" {
  type = string
}

variable "dev_workspace_id" {
  type = number
}

variable "stg_workspace_id" {
  type = number
}

variable "prod_workspace_id" {
  type = number
}
