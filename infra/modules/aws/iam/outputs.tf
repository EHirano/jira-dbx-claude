output "cross_account_role_arn" {
  description = "ARN of the Databricks cross-account IAM role"
  value       = aws_iam_role.databricks_cross_account.arn
}

output "instance_profile_arn" {
  description = "ARN of the Databricks instance profile"
  value       = aws_iam_instance_profile.databricks.arn
}

output "unity_catalog_storage_credential_role_arn" {
  description = "ARN of the Unity Catalog storage credential IAM role"
  value       = aws_iam_role.unity_catalog_storage_credential.arn
}
