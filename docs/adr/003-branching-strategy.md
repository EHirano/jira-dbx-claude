# ADR 003: Branching Strategy

**Status:** Accepted
**Date:** 2026-03-07

## Context

We need a branching strategy that:
1. Maps cleanly to three deployment environments (dev, stg, prod)
2. Integrates with Jira ticket tracking
3. Works well with Claude Code's automated PR workflow
4. Provides appropriate protection for production

## Decision

Use **GitFlow** with environment-mapped long-lived branches and Jira key enforcement.

## Branch Model

```
main       ← production (2 approvals, manual deployment gate)
staging    ← staging environment (1 approval)
develop    ← development environment (1 approval, integration branch)
feature/PROJ-XXX-desc    ← Claude creates from develop
fix/PROJ-XXX-desc
hotfix/PROJ-XXX-desc     ← from main, emergency only
```

## Rationale

1. **Environment-branch mapping** simplifies CD triggers: push to `develop` → deploy to dev. No need for complex environment promotion logic.

2. **Jira key in branch name** enables automatic ticket linking and PR title enforcement.

3. **Claude workflow fits cleanly**: Claude creates `feature/` branches from `develop`, opens PRs to `develop`. Humans handle the `develop → staging → main` promotions.

4. **Manual gate on prod** via GitHub Environments approval requirement prevents accidental production deploys.

## Branch Protection Rules

| Branch | Required Approvals | Squash Merge | Signed Commits | Required Status Checks |
|---|---|---|---|---|
| `main` | 2 | Yes | Yes | ci-python, ci-terraform, ci-dab, pr-jira-check |
| `staging` | 1 | Yes | Yes | ci-python, ci-dab, pr-jira-check |
| `develop` | 1 | No | No | ci-python, ci-dab |

## Merge Flow

```
feature/PROJ-123 → develop  (squash or merge commit, Claude opens this PR)
develop → staging            (merge commit, engineer creates PR)
staging → main               (merge commit, 2 approvals + deployment approval)
```

## Hotfix Flow

```
hotfix/PROJ-XXX → main (emergency fix, 2 approvals)
main → staging          (back-merge)
staging → develop       (back-merge)
```

## Consequences

- Three long-lived branches that can never be deleted
- Claude only ever targets `develop` with its PRs
- All production deployments are traceable to a specific PR + Jira ticket
- Hotfixes require manual back-merges (small cost for the safety benefit)
