# unity-catalog/main.tf — Unity Catalog catalogs and schemas

resource "databricks_catalog" "env" {
  name    = var.catalog_name
  comment = "${var.environment} catalog — medallion architecture"

  properties = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "databricks_schema" "bronze" {
  catalog_name = databricks_catalog.env.id
  name         = "bronze"
  comment      = "Raw ingestion layer — append-only, minimal transformation"
}

resource "databricks_schema" "silver" {
  catalog_name = databricks_catalog.env.id
  name         = "silver"
  comment      = "Cleansed and validated layer"
}

resource "databricks_schema" "gold" {
  catalog_name = databricks_catalog.env.id
  name         = "gold"
  comment      = "Aggregated and business-ready layer"
}

resource "databricks_schema" "sandbox" {
  count        = var.environment == "dev" ? 1 : 0
  catalog_name = databricks_catalog.env.id
  name         = "sandbox"
  comment      = "Exploratory sandbox — dev environment only"
}
