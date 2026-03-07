variable "project" { type = string }
variable "environment" { type = string }

variable "databricks_external_id" {
  description = "External ID for Databricks cross-account role trust"
  type        = string
  sensitive   = true
}

variable "unity_catalog_external_id" {
  description = "External ID for Unity Catalog storage credential trust"
  type        = string
  sensitive   = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
