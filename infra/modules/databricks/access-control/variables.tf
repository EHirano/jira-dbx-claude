variable "catalog_name" { type = string }
variable "environment" { type = string }

variable "group_names" {
  description = "List of Databricks groups to create"
  type        = list(string)
  default = [
    "data-engineers",
    "data-analysts",
    "admins",
  ]
}
