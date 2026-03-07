# compute/main.tf — SQL warehouses for analytics

resource "databricks_sql_endpoint" "main" {
  name             = "${var.project}-${var.environment}-sql-warehouse"
  cluster_size     = var.environment == "prod" ? "Medium" : "X-Small"
  max_num_clusters = var.environment == "prod" ? 3 : 1
  auto_stop_mins   = 30

  tags {
    custom_tags {
      key   = "environment"
      value = var.environment
    }
    custom_tags {
      key   = "managed_by"
      value = "terraform"
    }
  }
}
