# Onboarding Guide

## Prerequisites

- Python 3.11 (`pyenv install 3.11` or use `.python-version`)
- Terraform 1.7+
- Databricks CLI v0.200+
- Node.js 18+ (for MCP servers)
- AWS CLI v2
- `pre-commit` installed globally

## Local Setup

```bash
# Clone the repo
git clone git@github.com:<org>/jira-dbx-claude.git
cd jira-dbx-claude

# Run setup script
./scripts/setup_local_dev.sh
```

The setup script will:
1. Create a Python virtual environment
2. Install all dev dependencies
3. Install and configure `pre-commit` hooks
4. Check that Databricks CLI and Terraform are installed
5. Create a `.env` file template

## Configure Your Environment

Copy and fill in `.env` (never commit this file):

```bash
cp .env.example .env
```

Required variables:
```
DATABRICKS_HOST=https://<workspace>.azuredatabricks.net
DATABRICKS_TOKEN=<personal-access-token>
JIRA_BASE_URL=https://<org>.atlassian.net
JIRA_EMAIL=<your-email>
JIRA_API_TOKEN=<jira-api-token>
GITHUB_TOKEN=<github-personal-access-token>
```

## Using Claude Code

Install Claude Code CLI if you haven't:
```bash
npm install -g @anthropic-ai/claude-code
```

Start a session in the repo root:
```bash
claude
```

### Implement a Jira ticket
```
/jira-implement PROJ-123
```

Claude will read the ticket, create a branch, implement the code, write tests, validate, and open a PR.

### Other commands
- `/deploy-dev` — validate everything before requesting a dev deploy
- `/run-pipeline <name>` — inspect a pipeline or job status

## Running Tests Locally

```bash
# Unit tests only (no Databricks connection needed)
pytest tests/unit/ -v --cov=src --cov-report=term-missing

# All validations
./scripts/validate_all.sh
```

## Branching and Git Workflow

See [CLAUDE.md](../CLAUDE.md#branching-strategy) for the full branching model.

Quick reference:
```bash
# Start work on a ticket
./scripts/create_branch.sh PROJ-123 "short description"

# This creates: feature/PROJ-123-short-description from develop
```

## Accessing Databricks

The dev workspace is available at `$DATABRICKS_HOST`. Use the Databricks CLI:
```bash
databricks workspace ls /
databricks pipelines list
databricks jobs list
```

## Getting Help

- Architecture questions: `docs/architecture.md`
- Governance details: `docs/databricks-governance.md`
- Jira workflow: `docs/jira-workflow.md`
- Ask in `#data-engineering` Slack channel
