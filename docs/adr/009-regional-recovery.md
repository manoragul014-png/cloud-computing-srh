# ADR 009: Regional disaster recovery

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

99.5% monthly availability, zone resilience and maximum one-hour regional data loss.

## Options considered
1. **Option 1:** Single-region infrastructure only.
2. **Option 2:** Always-running active-active regional infrastructure.
3. **Option 3:** Regional managed services with incremental cross-region backups.

## Decision
Option 3. Copy raw data to Belgium every 15 minutes. Rebuild Cloud Run and tenant BigQuery datasets on demand. Target RPO of one hour and regional RTO of two hours, subject to recovery testing.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** Backup storage, operations, transfer and replication compute are included in the $299.17 forecast. Extraordinary recovery usage is additional.
- **Freshness:** Monitor replication watermark and alert at 30 minutes.
- **Complexity:** Recovery runbook, deployment artifacts and restore drills.
- **What gets harder:** Regional recovery time and completeness of archived data.
