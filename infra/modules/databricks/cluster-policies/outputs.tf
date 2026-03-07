output "pipeline_policy_id" {
  value = databricks_cluster_policy.pipeline.id
}

output "interactive_policy_id" {
  value = databricks_cluster_policy.interactive.id
}
