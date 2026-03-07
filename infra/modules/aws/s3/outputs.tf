output "raw_bucket_name" {
  description = "Name of the raw data S3 bucket"
  value       = aws_s3_bucket.buckets["raw"].bucket
}

output "raw_bucket_arn" {
  description = "ARN of the raw data S3 bucket"
  value       = aws_s3_bucket.buckets["raw"].arn
}

output "checkpoints_bucket_name" {
  description = "Name of the checkpoints S3 bucket"
  value       = aws_s3_bucket.buckets["checkpoints"].bucket
}

output "unity_catalog_root_bucket_name" {
  description = "Name of the Unity Catalog root S3 bucket"
  value       = var.create_unity_catalog_bucket ? aws_s3_bucket.unity_catalog_root[0].bucket : null
}
