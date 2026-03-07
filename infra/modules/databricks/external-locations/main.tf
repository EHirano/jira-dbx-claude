# external-locations/main.tf — Unity Catalog external locations backed by S3

resource "databricks_storage_credential" "main" {
  name = "${var.project}-${var.environment}-storage-credential"

  aws_iam_role {
    role_arn = var.storage_credential_role_arn
  }

  comment = "Storage credential for ${var.environment} external locations"
}

resource "databricks_external_location" "raw_ingest" {
  name            = "raw-ingest-${var.environment}"
  url             = "s3://${var.raw_bucket_name}/"
  credential_name = databricks_storage_credential.main.id
  comment         = "Raw data landing zone for ${var.environment}"
}

resource "databricks_external_location" "checkpoints" {
  name            = "checkpoints-${var.environment}"
  url             = "s3://${var.checkpoints_bucket_name}/"
  credential_name = databricks_storage_credential.main.id
  comment         = "DLT streaming checkpoints for ${var.environment}"
}

# Grants on external locations
resource "databricks_grants" "raw_ingest" {
  external_location = databricks_external_location.raw_ingest.id

  grant {
    principal  = "pipeline-svc-${var.environment}"
    privileges = ["READ_FILES", "WRITE_FILES"]
  }

  grant {
    principal  = "data-engineers"
    privileges = ["READ_FILES"]
  }
}

resource "databricks_grants" "checkpoints" {
  external_location = databricks_external_location.checkpoints.id

  grant {
    principal  = "pipeline-svc-${var.environment}"
    privileges = ["READ_FILES", "WRITE_FILES"]
  }
}
