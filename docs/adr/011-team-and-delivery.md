# 011 — Team delivery and operations

**Status:** Proposed — 13 December 2026

## Context
Five engineers, staging, monitoring and rollback.

## Options
Manual changes; CI/CD with automated checks and isolated staging.

## Decision
Reviewed PR pipeline, scoped identities, remote Terraform state, tagged artifacts, canary and on-call.

## Consequences
- **Cost:** Cloud Build 300 minutes $1.80 gross; registry 6 GiB $0.60; logs/monitoring priced.
- **Freshness:** Canary avoids interrupting ingestion.
- **Complexity:** State locking and deployment approvals.
- **What gets harder:** Coordination, secrets and incident response.
