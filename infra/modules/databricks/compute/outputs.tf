output "sql_warehouse_id" {
  value = databricks_sql_endpoint.main.id
}

output "sql_warehouse_http_path" {
  value = databricks_sql_endpoint.main.http_path
}
