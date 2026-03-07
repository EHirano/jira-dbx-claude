# PR Title: `PROJ-XXX: Short imperative description`

> **PR title must start with the Jira key** (enforced by `pr-jira-check.yml`)

## Jira Ticket

[PROJ-XXX](https://your-org.atlassian.net/browse/PROJ-XXX)

## Summary

<!-- 2-3 sentences describing what this PR does and why -->

## Changes

<!-- Bullet list of what was changed -->
-
-

## Layer(s) Affected

- [ ] Bronze (ingestion)
- [ ] Silver (cleansing)
- [ ] Gold (aggregation)
- [ ] Terraform — AWS
- [ ] Terraform — Databricks governance
- [ ] DAB (jobs/pipelines)
- [ ] Shared library
- [ ] Tests only

## Testing

- [ ] Unit tests pass (`pytest tests/unit/`)
- [ ] Coverage ≥ 80% (`--cov-fail-under=80`)
- [ ] `databricks bundle validate --target dev` passes
- [ ] `ruff check src/ tests/` passes

## Checklist

- [ ] PR title includes Jira key
- [ ] No secrets or credentials in code
- [ ] No hardcoded catalog/schema names (using `config.catalog_name`)
- [ ] New tables follow the Unity Catalog naming convention
- [ ] `@dlt.expect_or_drop` used for PK/null constraints
- [ ] CLAUDE.md conventions followed

## Screenshots / Evidence

<!-- Optional: test run output, Databricks UI screenshots, etc. -->
