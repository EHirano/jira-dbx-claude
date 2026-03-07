# /jira-implement

Implement a Jira ticket end-to-end: read ticket → create branch → implement → test → PR.

## Usage

```
/jira-implement PROJ-123
```

## Steps

You are an expert data engineer. Follow these steps **in order** to implement the Jira ticket `$ARGUMENTS`:

### 1. Read the Ticket
Use the Jira MCP to fetch ticket `$ARGUMENTS`. Extract:
- Summary / title
- Technical Context (layer, catalog, schema, target table, source, write mode)
- Acceptance Criteria
- Implementation Notes for Claude (pattern file, secrets, DLT mode)
- Definition of Done checklist

### 2. Read the CLAUDE.md Files
Read `CLAUDE.md` (root), then the relevant sub-CLAUDE.md files:
- `src/CLAUDE.md` if implementing pipeline or job code
- `bundles/CLAUDE.md` if adding a new job or pipeline definition
- `terraform/CLAUDE.md` if infrastructure changes are required
- `tests/CLAUDE.md` for test patterns

### 3. Read the Pattern File
If the ticket specifies a "Related existing file to follow as pattern", read that file now to understand the exact structure to replicate.

### 4. Create the Branch
```bash
git fetch origin
git checkout develop
git pull origin develop
git checkout -b feature/$ARGUMENTS-<short-kebab-desc>
```
Use the ticket summary to derive `<short-kebab-desc>` (3-5 words, lowercase, hyphens).

### 5. Implement the Code
- Follow the DLT table pattern from `CLAUDE.md`
- Use `src.shared.config.get_config()` for all env/catalog references
- Use `src.shared.logger.get_logger(__name__)` for logging
- Add `@dlt.expect_or_drop` for hard constraints on PKs
- Place file in the correct medallion layer directory under `src/pipelines/`
- If a new job/pipeline is needed, add the YAML under `bundles/resources/`

### 6. Write Unit Tests
Create `tests/unit/pipelines/<layer>/test_<source>.py` following patterns in `tests/CLAUDE.md`.
Target: **≥80% coverage** of your new code.

### 7. Validate
Run these commands and fix any issues before committing:
```bash
ruff check src/ tests/ --fix
pytest tests/unit/ -v --cov=src --cov-report=term-missing
databricks bundle validate --target dev
```

### 8. Commit
```bash
git add <specific files — never `git add .`>
git commit -m "$ARGUMENTS: <imperative description matching ticket summary>"
```

### 9. Open PR
Use the GitHub MCP to open a PR:
- **Base branch:** `develop`
- **Title:** `$ARGUMENTS: <ticket summary>`
- **Body:** Use `.github/PULL_REQUEST_TEMPLATE.md` — fill in all sections
- **Labels:** based on ticket type (feature, fix, chore)

### Guardrails
- Never run `terraform apply`, `databricks bundle deploy`, or `git push --force`
- Never hardcode secrets
- Never commit to `main`, `staging`, or `develop` directly
- If you are unsure about any technical decision, ask before implementing
