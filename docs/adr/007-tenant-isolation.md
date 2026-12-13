# 007 — Tenant isolation and lifecycle

**Status:** Proposed — 13 December 2026

## Context
25 tenants require isolation and deletion within 30 days.

## Options
Separate full stacks; shared tables with row filters; shared compute and per-tenant datasets/topics/buckets.

## Decision
Shared compute, identity-bound routing and isolated data resources; scope IAM, test negative access, delete all tenant copies including backups.

## Consequences
- **Cost:** No per-tenant idle compute; 26th marginal $10.61 incl reserve across all resources.
- **Freshness:** Keep shared stream, measure per tenant.
- **Complexity:** Terraform tenant module and offboarding checklist.
- **What gets harder:** IAM boundaries and proof of deletion.
