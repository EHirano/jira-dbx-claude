output "workspace_url" {
  description = "Databricks workspace URL"
  value       = databricks_mws_workspaces.workspace.workspace_url
}

output "workspace_id" {
  description = "Databricks workspace ID"
  value       = databricks_mws_workspaces.workspace.workspace_id
}

output "workspace_token" {
  description = "Initial workspace token (use only for bootstrapping)"
  value       = databricks_mws_workspaces.workspace.token[0].token_value
  sensitive   = true
}
