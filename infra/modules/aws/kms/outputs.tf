output "key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.databricks.arn
}

output "key_id" {
  description = "ID of the KMS key"
  value       = aws_kms_key.databricks.key_id
}
