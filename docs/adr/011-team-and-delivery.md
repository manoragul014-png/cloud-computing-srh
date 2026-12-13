# ADR 011: Controlled deployment and team operations

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

Five engineers need separate environments, reviewed deployments and operational ownership.

## Options considered
1. **Option 1:** Manual production changes.
2. **Option 2:** Reviewed CI/CD pipeline with separate staging and production.

## Decision
Option 2. Use GitHub pull requests, Cloud Build, Artifact Registry, restricted Terraform remote state, staging, rollback and an on-call runbook.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** Cloud Build $1.80 and Artifact Registry $0.60 monthly gross. Monitoring and logging are also priced.
- **Freshness:** Canary deployments reduce interruption risk.
- **Complexity:** Deployment approvals, automated tests and state management.
- **What gets harder:** Team coordination, secrets and incident ownership.
