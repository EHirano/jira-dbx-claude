# /run-pipeline

Validate and inspect a Databricks pipeline or job (read-only operations only).

## Usage

```
/run-pipeline <pipeline-name-or-job-id>
```

## Steps

### 1. Validate the Bundle
```bash
databricks bundle validate --target dev
```

### 2. List Available Pipelines and Jobs
Use the Databricks MCP to list pipelines and jobs in the dev workspace.
Find the pipeline or job matching `$ARGUMENTS`.

### 3. Check Pipeline Status
Use the Databricks MCP to get the current status of the pipeline/job:
- Last run state
- Last run duration
- Any error messages

### 4. Inspect the Source Code
Read the corresponding source file under `src/pipelines/` or `src/jobs/` and summarize:
- What data it reads
- What transformations it applies
- What tables it writes
- What expectations/constraints are defined

### 5. Report
Provide a concise summary of:
- Pipeline/job definition
- Current status
- Any recent failures or warnings
- Suggested next steps if there are issues

**Claude never triggers pipeline runs or modifies pipeline configurations.**
