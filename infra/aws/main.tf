# infra/aws/main.tf

locals {
  common_tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }
}

module "kms" {
  source      = "../modules/aws/kms"
  project     = var.project
  environment = var.environment
  tags        = local.common_tags
}

module "networking" {
  source               = "../modules/aws/networking"
  project              = var.project
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  tags                 = local.common_tags
}

module "s3" {
  source      = "../modules/aws/s3"
  project     = var.project
  environment = var.environment
  kms_key_arn = module.kms.key_arn
  tags        = local.common_tags
}

module "iam" {
  source                    = "../modules/aws/iam"
  project                   = var.project
  environment               = var.environment
  databricks_external_id    = var.databricks_external_id
  unity_catalog_external_id = var.unity_catalog_external_id
  tags                      = local.common_tags
}

module "workspace" {
  source                 = "../modules/aws/databricks-workspace"
  project                = var.project
  environment            = var.environment
  aws_region             = var.aws_region
  databricks_account_id  = var.databricks_account_id
  cross_account_role_arn = module.iam.cross_account_role_arn
  workspace_bucket_name  = module.s3.raw_bucket_name
  vpc_id                 = module.networking.vpc_id
  private_subnet_ids     = module.networking.private_subnet_ids
  security_group_id      = module.networking.security_group_id
  providers              = { databricks = databricks.mws }
}
