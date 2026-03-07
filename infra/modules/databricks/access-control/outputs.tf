output "group_ids" {
  description = "Map of group display_name to group ID"
  value       = { for k, v in databricks_group.groups : k => v.id }
}
