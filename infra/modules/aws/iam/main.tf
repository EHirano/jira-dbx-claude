# iam/main.tf — IAM roles for Databricks workspace and Unity Catalog

data "aws_caller_identity" "current" {}

# Cross-account role for Databricks workspace deployment
resource "aws_iam_role" "databricks_cross_account" {
  name = "${var.project}-${var.environment}-databricks-cross-account"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::414351767826:root" } # Databricks account
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "sts:ExternalId" = var.databricks_external_id }
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "databricks_cross_account" {
  name = "databricks-cross-account-policy"
  role = aws_iam_role.databricks_cross_account.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ec2:*", "iam:PassRole", "iam:CreateServiceLinkedRole"]
        Resource = "*"
      }
    ]
  })
}

# Instance profile for cluster nodes to access S3
resource "aws_iam_role" "databricks_instance_profile" {
  name = "${var.project}-${var.environment}-databricks-instance"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

resource "aws_iam_instance_profile" "databricks" {
  name = "${var.project}-${var.environment}-databricks-instance"
  role = aws_iam_role.databricks_instance_profile.name
}

resource "aws_iam_role_policy" "databricks_s3_access" {
  name = "s3-data-access"
  role = aws_iam_role.databricks_instance_profile.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
        Resource = [
          "arn:aws:s3:::${var.project}-raw-${var.environment}",
          "arn:aws:s3:::${var.project}-raw-${var.environment}/*",
          "arn:aws:s3:::${var.project}-checkpoints-${var.environment}",
          "arn:aws:s3:::${var.project}-checkpoints-${var.environment}/*",
        ]
      }
    ]
  })
}

# Storage credential role for Unity Catalog external locations
resource "aws_iam_role" "unity_catalog_storage_credential" {
  name = "${var.project}-${var.environment}-uc-storage-credential"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::414351767826:role/unity-catalog-prod-IAM-role" }
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "sts:ExternalId" = var.unity_catalog_external_id }
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "unity_catalog_s3" {
  name = "unity-catalog-s3-access"
  role = aws_iam_role.unity_catalog_storage_credential.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket",
                  "s3:GetBucketLocation", "s3:GetLifecycleConfiguration"]
        Resource = [
          "arn:aws:s3:::${var.project}-raw-${var.environment}",
          "arn:aws:s3:::${var.project}-raw-${var.environment}/*",
          "arn:aws:s3:::${var.project}-checkpoints-${var.environment}",
          "arn:aws:s3:::${var.project}-checkpoints-${var.environment}/*",
        ]
      }
    ]
  })
}
