output "catalog_name" {
  value = databricks_catalog.env.name
}

output "bronze_schema_name" {
  value = databricks_schema.bronze.name
}

output "silver_schema_name" {
  value = databricks_schema.silver.name
}

output "gold_schema_name" {
  value = databricks_schema.gold.name
}
