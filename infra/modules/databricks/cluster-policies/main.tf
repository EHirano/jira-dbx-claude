# cluster-policies/main.tf — Cluster policies for cost control and governance

resource "databricks_cluster_policy" "pipeline" {
  name = "${var.environment}-pipeline-policy"

  definition = jsonencode({
    "spark_version" : { "type" : "unlimited", "defaultValue" : "auto:latest-lts" },
    "node_type_id" : { "type" : "unlimited", "defaultValue" : "m5.xlarge" },
    "driver_node_type_id" : { "type" : "unlimited", "defaultValue" : "m5.xlarge" },
    "autoscale.min_workers" : { "type" : "range", "minValue" : 1, "maxValue" : 4, "defaultValue" : 1 },
    "autoscale.max_workers" : { "type" : "range", "minValue" : 2, "maxValue" : 10, "defaultValue" : 4 },
    "aws_attributes.availability" : {
      "type"         : "allowlist",
      "values"       : var.environment == "prod" ? ["ON_DEMAND"] : ["SPOT_WITH_FALLBACK"],
      "defaultValue" : var.environment == "prod" ? "ON_DEMAND" : "SPOT_WITH_FALLBACK"
    }
  })
}

resource "databricks_cluster_policy" "interactive" {
  name = "${var.environment}-interactive-policy"

  definition = jsonencode({
    "spark_version" : { "type" : "unlimited", "defaultValue" : "auto:latest-lts" },
    "autotermination_minutes" : { "type" : "fixed", "value" : 60 },
    "autoscale.min_workers" : { "type" : "range", "minValue" : 1, "maxValue" : 2, "defaultValue" : 1 },
    "autoscale.max_workers" : { "type" : "range", "minValue" : 2, "maxValue" : 6, "defaultValue" : 4 }
  })
}
