output "raw_ingest_location_name" {
  value = databricks_external_location.raw_ingest.name
}

output "checkpoints_location_name" {
  value = databricks_external_location.checkpoints.name
}

output "storage_credential_name" {
  value = databricks_storage_credential.main.name
}
