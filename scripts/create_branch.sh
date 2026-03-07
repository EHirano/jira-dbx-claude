#!/usr/bin/env bash
# create_branch.sh — Create a feature branch from develop for a Jira ticket
#
# Usage: ./scripts/create_branch.sh PROJ-123 "short description of ticket"
# Output: feature/PROJ-123-short-description-of-ticket (checked out)
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <JIRA-KEY> <short description>"
  echo "Example: $0 PROJ-123 'add bronze ingestion source a'"
  exit 1
fi

JIRA_KEY="$1"
DESCRIPTION="$2"

# Validate Jira key format
if ! echo "$JIRA_KEY" | grep -qE '^[A-Z]+-[0-9]+$'; then
  echo "ERROR: Jira key must match pattern [A-Z]+-[0-9]+ (e.g. PROJ-123)"
  exit 1
fi

# Convert description to kebab-case: lowercase, spaces → hyphens, remove special chars
SLUG=$(echo "$DESCRIPTION" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9 ]//g' | tr ' ' '-' | sed 's/--*/-/g' | sed 's/^-//' | sed 's/-$//')

BRANCH="feature/${JIRA_KEY}-${SLUG}"

echo "--> Fetching latest from origin"
git fetch origin

echo "--> Switching to develop and pulling latest"
git checkout develop
git pull origin develop

echo "--> Creating branch: $BRANCH"
git checkout -b "$BRANCH"

echo ""
echo "==> Branch created: $BRANCH"
echo "    You are now on: $(git branch --show-current)"
echo ""
echo "    When done, commit and push:"
echo "    git add <files>"
echo "    git commit -m \"$JIRA_KEY: <description>\""
echo "    git push -u origin $BRANCH"
