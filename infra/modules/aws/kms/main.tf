# kms/main.tf — KMS keys for encryption at rest

data "aws_caller_identity" "current" {}

resource "aws_kms_key" "databricks" {
  description             = "${var.project}-${var.environment} Databricks encryption key"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "Enable IAM User Permissions"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid    = "Allow S3 to use the key"
        Effect = "Allow"
        Principal = { Service = "s3.amazonaws.com" }
        Action   = ["kms:GenerateDataKey", "kms:Decrypt"]
        Resource = "*"
      }
    ]
  })

  tags = merge(var.tags, { Name = "${var.project}-${var.environment}-kms" })
}

resource "aws_kms_alias" "databricks" {
  name          = "alias/${var.project}-${var.environment}-databricks"
  target_key_id = aws_kms_key.databricks.key_id
}
