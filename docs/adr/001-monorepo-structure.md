# ADR 001: Monorepo Structure

**Status:** Accepted
**Date:** 2026-03-07

## Context

We need to decide whether to use a monorepo (all components in one repository) or a polyrepo (separate repositories for Terraform, DAB, Python code, etc.).

## Decision

Use a **monorepo** with clear directory boundaries.

## Rationale

1. **Schema changes span multiple components.** A change to a Bronze table schema requires updates to:
   - The DLT Python file (`src/pipelines/bronze/`)
   - The Silver cleansing logic (`src/pipelines/silver/`)
   - Unit tests (`tests/unit/`)
   - Potentially DAB resource YAML (`bundles/resources/`)

   A monorepo lets Claude (and humans) make all these changes atomically in one PR.

2. **Claude needs full context.** Claude Code reads the entire repo structure to understand patterns. With a monorepo, Claude can read `src/pipelines/bronze/ingest_source_b.py` as a pattern when implementing `ingest_source_a.py`.

3. **Single CI/CD pipeline.** One PR can contain Python + DAB + Terraform changes that all need to be deployed together, validated together, and reviewed together.

4. **Simplified onboarding.** One `git clone`, one `setup_local_dev.sh`, one CLAUDE.md root file.

## Trade-offs

- **Repository size** grows over time. Mitigated by `.gitignore` for large data files and using S3 for fixtures.
- **Blast radius of changes** requires more careful CI/CD scoping. Mitigated by path-filtered workflows.
- **Different team ownership** (infra vs data) of different directories. Mitigated by `CODEOWNERS`.

## Consequences

- All components versioned together — a tag covers Terraform + DAB + Python
- `CODEOWNERS` enforces appropriate review gates per directory
- GitHub Actions use path filters to only run relevant checks
