# 009 — Regional recovery

**Status:** Proposed — 13 December 2026

## Context
99.5% service availability and regional RPO <=1h.

## Options
One region only; active-active; regional primary plus incremental backup.

## Decision
15-minute copies to Belgium, per-tenant backup, recovery images and IaC; verify watermark and restore to standby region.

## Consequences
- **Cost:** Backup storage/ops/transfer and copy compute included in $299.17 planned total.
- **Freshness:** Alert if watermark >=30 min; measure recovery separately.
- **Complexity:** Restore runbook and region drill.
- **What gets harder:** Cross-region outage, pre-archive gaps, deletion propagation.
