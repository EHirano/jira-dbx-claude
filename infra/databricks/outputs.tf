output "catalog_name" {
  value = module.unity_catalog.catalog_name
}

output "pipeline_policy_id" {
  value = module.cluster_policies.pipeline_policy_id
}

output "sql_warehouse_id" {
  value = module.compute.sql_warehouse_id
}

output "sql_warehouse_http_path" {
  value = module.compute.sql_warehouse_http_path
}
