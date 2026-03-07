variable "project" {
  type    = string
  default = "jira-dbx-claude"
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type = string
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "databricks_account_id" {
  type      = string
  sensitive = true
}

variable "databricks_external_id" {
  type      = string
  sensitive = true
}

variable "unity_catalog_external_id" {
  type      = string
  sensitive = true
}
