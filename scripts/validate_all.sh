#!/usr/bin/env bash
# validate_all.sh — Run all validation checks locally before pushing
# Mirrors what CI does so there are no surprises in GitHub Actions
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PASS=0
FAIL=0

run_check() {
  local name="$1"
  shift
  echo ""
  echo "==> $name"
  if "$@"; then
    echo "    [PASS] $name"
    PASS=$((PASS + 1))
  else
    echo "    [FAIL] $name"
    FAIL=$((FAIL + 1))
  fi
}

# ---- Python ----
run_check "Ruff lint" ruff check src/ tests/
run_check "Ruff format check" ruff format --check src/ tests/
run_check "Pytest unit tests" pytest tests/unit/ -v --cov=src --cov-report=term-missing --cov-fail-under=80

# ---- Terraform fmt ----
run_check "Terraform fmt check" terraform fmt -check -recursive infra/

# ---- DAB validate ----
if command -v databricks &>/dev/null; then
  run_check "DAB validate (dev)" bash -c "cd bundles && databricks bundle validate --target dev"
else
  echo ""
  echo "==> DAB validate — SKIPPED (databricks CLI not found)"
fi

# ---- Pre-commit ----
if command -v pre-commit &>/dev/null; then
  run_check "Pre-commit hooks" pre-commit run --all-files
else
  echo ""
  echo "==> Pre-commit — SKIPPED (pre-commit not installed)"
fi

# ---- Summary ----
echo ""
echo "============================================"
echo "  Results: $PASS passed, $FAIL failed"
echo "============================================"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
