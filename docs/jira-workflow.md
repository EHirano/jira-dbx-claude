# Jira Workflow

## Overview

Every code change must be linked to a Jira ticket. Claude reads the ticket to understand context and implements accordingly.

## Ticket Template

When creating a new Jira ticket, use the following structure:

```markdown
## Summary
[COMPONENT] Imperative description
Example: [PIPELINE] Add bronze ingestion for Source A

## Technical Context
- Layer(s): Bronze / Silver / Gold / Terraform / Governance / DAB
- Catalog/Schema: dev.bronze
- Target table: bronze.raw_source_a
- Source: REST API / S3 / Kafka / DB, location, auth (secret scope reference)
- Data format: JSON/CSV/Parquet/Delta
- Estimated volume: X records/day
- Write mode: append / overwrite / merge
- Dependencies: PROJ-XXX (blocks), PROJ-YYY (blocked by)
- Related existing file to follow as pattern: src/pipelines/bronze/ingest_source_b.py

## Acceptance Criteria
- [ ] Table exists in dev catalog after pipeline run
- [ ] Null PKs quarantined to _quarantine table
- [ ] Pipeline completes < 15 min for full daily load
- [ ] Unit tests pass, >80% coverage
- [ ] bundle validate passes

## Testing Requirements
- Unit: test valid records, null PK quarantine, schema match, retry logic
- Integration: run against dev workspace with fixture data (if applicable)

## Implementation Notes for Claude
- Follow pattern: src/pipelines/bronze/ingest_source_b.py
- Secret scope: databricks.secrets.get("source-a", "oauth-token")
- Use dlt.read_stream() (append-only source)
- Convert ts field: Unix epoch ms → TimestampType

## Definition of Done
- [ ] Feature branch with green CI
- [ ] PR opened to develop with Jira key in title
- [ ] Approved + deployed to dev
- [ ] Acceptance criteria verified
```

## Ticket Components

| Field | Required | Notes |
|---|---|---|
| Layer(s) | Yes | Drives which CLAUDE.md Claude reads |
| Target table | Yes | Determines file naming |
| Pattern file | Strongly recommended | Reduces implementation variance |
| Secret scope | Yes (if secrets needed) | Never put actual token values |
| Write mode | Yes | Determines DLT streaming vs batch approach |

## Workflow States

```
Backlog → To Do → In Progress (Claude picks up) → In Review (PR open) → Done (merged to develop) → Deployed (to dev)
```

Claude updates the Jira ticket status when it opens the PR (via Jira MCP).

## Branch Naming from Ticket

The `/jira-implement` command derives the branch name automatically:

```
PROJ-123: Add bronze ingestion for Source A
  → feature/PROJ-123-add-bronze-ingestion-source-a
```

Rules:
- Prefix: `feature/` (default), `fix/`, `chore/`, `refactor/`, `hotfix/`
- Jira key uppercase: `PROJ-123`
- Description: lowercase, hyphens, 3-5 words, no special chars

## PR Requirements

- Title must match: `PROJ-XXX: <description>` (enforced by `pr-jira-check.yml`)
- All CI checks must pass before merge
- At least 1 approval required for `develop`
