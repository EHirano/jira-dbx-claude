# CLAUDE.md — bundles/

## Overview

This directory contains the Databricks Asset Bundle (DAB) definition for all pipelines and jobs.

```
bundles/
├── databricks.yml               Root bundle manifest
├── resources/
│   ├── jobs/                    Databricks jobs (orchestration)
│   └── pipelines/               DLT pipeline definitions
├── environments/                Target-specific overrides
└── variables/                   Variable values per environment
```

## How to Add a New DLT Pipeline

1. Create `resources/pipelines/<name>.yml` (copy `dlt_bronze_silver.yml` as template)
2. Set `libraries[].notebook.path` to the DLT notebook path in the workspace, OR
   `libraries[].file.path` to the relative Python file path under `src/`
3. Reference catalog and schema via `${var.catalog_name}`
4. Add `bundle validate --target dev` to verify

### Pipeline YAML Template

```yaml
resources:
  pipelines:
    <pipeline_name>:
      name: "${var.environment}-<pipeline_name>"
      catalog: ${var.catalog_name}
      schema: <target_schema>
      development: ${var.dlt_development_mode}
      channel: CURRENT
      photon: false

      clusters:
        - label: default
          autoscale:
            min_workers: 1
            max_workers: 4
            mode: ENHANCED

      libraries:
        - file:
            path: ../src/pipelines/<layer>/<file>.py

      configuration:
        environment: ${var.environment}
        catalog_name: ${var.catalog_name}
```

## How to Add a New Job

1. Create `resources/jobs/<name>.yml`
2. Reference cluster policy from Terraform output (use variable)
3. Set `schedule.pause_status: ${var.schedule_pause_status}` — this PAUSES schedules in dev

### Job YAML Template

```yaml
resources:
  jobs:
    <job_name>:
      name: "${var.environment}-<job_name>"
      schedule:
        quartz_cron_expression: "0 0 6 * * ?"
        timezone_id: "UTC"
        pause_status: ${var.schedule_pause_status}

      tasks:
        - task_key: main
          python_wheel_task:
            package_name: jira_dbx_claude
            entry_point: <module>:<function>
          new_cluster:
            spark_version: "auto:latest-lts"
            node_type_id: "m5.xlarge"
            num_workers: 2
```

## Commands Claude Can Run

```bash
databricks bundle validate --target dev
databricks bundle validate --target stg
```

## Commands Claude Must NEVER Run

```bash
databricks bundle deploy
databricks bundle run
databricks bundle destroy
```

## Variable Precedence

Variables are resolved in this order (highest wins):
1. CLI `--var key=value`
2. Target `variables:` block in `databricks.yml`
3. `variables/<env>.yml` files (included via root manifest)
4. `variables.default` in `databricks.yml`
