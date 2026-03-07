# infra/databricks/main.tf

module "unity_catalog" {
  source       = "../modules/databricks/unity-catalog"
  catalog_name = var.catalog_name
  environment  = var.environment
}

module "access_control" {
  source       = "../modules/databricks/access-control"
  catalog_name = module.unity_catalog.catalog_name
  environment  = var.environment
}

module "cluster_policies" {
  source      = "../modules/databricks/cluster-policies"
  environment = var.environment
}

module "external_locations" {
  source                      = "../modules/databricks/external-locations"
  project                     = var.project
  environment                 = var.environment
  storage_credential_role_arn = var.uc_storage_credential_role_arn
  raw_bucket_name             = var.raw_bucket_name
  checkpoints_bucket_name     = var.checkpoints_bucket_name
}

module "compute" {
  source      = "../modules/databricks/compute"
  project     = var.project
  environment = var.environment
}
