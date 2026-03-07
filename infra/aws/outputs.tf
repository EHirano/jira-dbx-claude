output "workspace_url" {
  value = module.workspace.workspace_url
}

output "workspace_id" {
  value = module.workspace.workspace_id
}

output "raw_bucket_name" {
  value = module.s3.raw_bucket_name
}

output "checkpoints_bucket_name" {
  value = module.s3.checkpoints_bucket_name
}

output "unity_catalog_storage_credential_role_arn" {
  value = module.iam.unity_catalog_storage_credential_role_arn
}
