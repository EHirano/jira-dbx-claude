# s3/main.tf — Data lake and utility S3 buckets

locals {
  buckets = {
    raw         = "${var.project}-raw-${var.environment}"
    checkpoints = "${var.project}-checkpoints-${var.environment}"
  }
}

resource "aws_s3_bucket" "buckets" {
  for_each = local.buckets
  bucket   = each.value
  tags     = merge(var.tags, { Name = each.value, purpose = each.key })
}

resource "aws_s3_bucket_versioning" "buckets" {
  for_each = aws_s3_bucket.buckets
  bucket   = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "buckets" {
  for_each = aws_s3_bucket.buckets
  bucket   = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "buckets" {
  for_each                = aws_s3_bucket.buckets
  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Unity Catalog root storage bucket (shared across envs, created once)
resource "aws_s3_bucket" "unity_catalog_root" {
  count  = var.create_unity_catalog_bucket ? 1 : 0
  bucket = "${var.project}-unity-catalog-root"
  tags   = merge(var.tags, { Name = "${var.project}-unity-catalog-root", purpose = "unity-catalog" })
}

resource "aws_s3_bucket_public_access_block" "unity_catalog_root" {
  count                   = var.create_unity_catalog_bucket ? 1 : 0
  bucket                  = aws_s3_bucket.unity_catalog_root[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
