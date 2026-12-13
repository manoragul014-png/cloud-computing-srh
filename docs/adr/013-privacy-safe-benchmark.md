# ADR 013: Privacy-safe daily market benchmark

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

Shippers need daily carrier comparisons on the same lanes without exposing another shipper's information.

## Options considered
1. **Option 1:** Publish detailed cross-tenant records.
2. **Option 2:** Publish averages without privacy thresholds.
3. **Option 3:** Publish aggregate statistics with minimum cohort sizes.

## Decision
Option 3. Calculate daily carrier and lane averages. Suppress cohorts with fewer than five distinct shippers or insufficient shipments. Publish only approved aggregates to dashboards. Test re-identification risk.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** Scheduled BigQuery queries are included in the redesign forecast.
- **Freshness:** Daily benchmark refresh.
- **Complexity:** Aggregation, suppression rules and privacy validation.
- **What gets harder:** Sparse lanes and the risk of inferring competitor performance.
