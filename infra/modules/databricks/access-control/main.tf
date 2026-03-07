# access-control/main.tf — Groups and catalog grants

resource "databricks_group" "groups" {
  for_each     = toset(var.group_names)
  display_name = each.value
}

# Catalog-level grants
resource "databricks_grants" "catalog_data_engineers" {
  catalog = var.catalog_name

  grant {
    principal  = "data-engineers"
    privileges = var.environment != "prod" ? ["USE_CATALOG", "CREATE_SCHEMA", "USE_SCHEMA", "CREATE_TABLE", "MODIFY"] : ["USE_CATALOG", "USE_SCHEMA", "SELECT"]
  }
}

resource "databricks_grants" "catalog_analysts" {
  catalog = var.catalog_name

  grant {
    principal  = "data-analysts"
    privileges = ["USE_CATALOG"]
  }
}

resource "databricks_grants" "catalog_pipeline_svc" {
  catalog = var.catalog_name

  grant {
    principal  = "pipeline-svc-${var.environment}"
    privileges = ["USE_CATALOG", "USE_SCHEMA", "CREATE_TABLE", "MODIFY", "SELECT"]
  }
}

# Schema-level grants for analysts
resource "databricks_grants" "gold_analysts" {
  schema = "${var.catalog_name}.gold"

  grant {
    principal  = "data-analysts"
    privileges = ["USE_SCHEMA", "SELECT"]
  }
}

resource "databricks_grants" "silver_analysts_stg_prod" {
  count  = var.environment != "dev" ? 1 : 0
  schema = "${var.catalog_name}.silver"

  grant {
    principal  = "data-analysts"
    privileges = ["USE_SCHEMA", "SELECT"]
  }
}
