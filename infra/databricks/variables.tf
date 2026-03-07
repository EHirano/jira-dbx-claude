variable "project" {
  type    = string
  default = "jira-dbx-claude"
}

variable "environment" {
  type = string
}

variable "catalog_name" {
  type = string
}

variable "databricks_host" {
  type      = string
  sensitive = true
}

variable "databricks_token" {
  type      = string
  sensitive = true
}

variable "uc_storage_credential_role_arn" {
  type = string
}

variable "raw_bucket_name" {
  type = string
}

variable "checkpoints_bucket_name" {
  type = string
}
