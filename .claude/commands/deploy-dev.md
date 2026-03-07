# /deploy-dev

Validate and prepare a deploy to the dev environment (CI/CD handles the actual deploy).

## Usage

```
/deploy-dev
```

## Steps

### 1. Check Current Branch
```bash
git status
git branch --show-current
```
Warn if on `main`, `staging`, or `develop` — deploys should come from feature branches merged to `develop`.

### 2. Validate Python
```bash
ruff check src/ tests/
pytest tests/unit/ -v --cov=src --cov-report=term-missing
```
Fix any issues before proceeding.

### 3. Validate DAB
```bash
databricks bundle validate --target dev
```

### 4. Validate Terraform (if terraform/ was changed)
```bash
terraform fmt -check -recursive terraform/
cd terraform/environments/dev/aws && terraform validate
cd terraform/environments/dev/databricks && terraform validate
```

### 5. Summary
Report the validation results. If all pass, instruct the user to:
- Merge the feature branch to `develop` via PR
- The `cd-dev.yml` GitHub Actions workflow will automatically deploy to dev

**Claude never runs `terraform apply` or `databricks bundle deploy`.**
