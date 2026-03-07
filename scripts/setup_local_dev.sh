#!/usr/bin/env bash
# setup_local_dev.sh — One-time local development environment setup
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Setting up local dev environment for jira-dbx-claude"

# ---- Python virtual environment ----
if [ ! -d ".venv" ]; then
  echo "--> Creating Python virtual environment (.venv)"
  python3 -m venv .venv
fi

echo "--> Activating virtual environment"
# shellcheck disable=SC1091
source .venv/bin/activate

echo "--> Installing Python dev dependencies"
pip install --upgrade pip
pip install -r requirements-dev.txt

# ---- Pre-commit hooks ----
echo "--> Installing pre-commit hooks"
pre-commit install

# ---- Check required tools ----
echo "--> Checking required tools"

check_tool() {
  if command -v "$1" &>/dev/null; then
    echo "    [OK] $1 ($(command -v "$1"))"
  else
    echo "    [MISSING] $1 — please install it"
  fi
}

check_tool terraform
check_tool databricks
check_tool aws
check_tool jq

# ---- Create .env template if it doesn't exist ----
if [ ! -f ".env" ]; then
  echo "--> Creating .env template"
  cat > .env << 'EOF'
# Local development environment variables
# NEVER commit this file to git

ENVIRONMENT=dev
CATALOG_NAME=dev
PROJECT=jira-dbx-claude

# Databricks
DATABRICKS_HOST=https://adb-REPLACE.azuredatabricks.net
DATABRICKS_TOKEN=REPLACE_ME

# AWS
AWS_REGION=us-east-1

# Jira MCP
JIRA_BASE_URL=https://REPLACE.atlassian.net
JIRA_EMAIL=REPLACE_ME@example.com
JIRA_API_TOKEN=REPLACE_ME

# GitHub MCP
GITHUB_TOKEN=REPLACE_ME

# Slack (optional)
SLACK_WEBHOOK_URL=
EOF
  echo "    Created .env — fill in your credentials"
fi

echo ""
echo "==> Setup complete!"
echo "    Activate venv: source .venv/bin/activate"
echo "    Fill in .env with your credentials"
echo "    Run tests: pytest tests/unit/ -v"
