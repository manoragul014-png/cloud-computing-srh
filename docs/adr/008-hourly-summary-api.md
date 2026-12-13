# ADR 008: Half-hour summary refresh

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

Alpine accepts one-hour freshness in exchange for a $15 average monthly cost per shipper.

## Options considered
1. **Option 1:** Retain the original 15-minute freshness target.
2. **Option 2:** Refresh analytical summaries every 30 minutes.
3. **Option 3:** Refresh only once per hour.

## Decision
Option 2. Keep continuous ingestion but materialize summaries every 30 minutes. Stop unnecessarily frequent dashboard queries. Alpine loses the tighter 15-minute freshness target.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** BigQuery query charges are included in the $299.17 platform estimate without free allowances.
- **Freshness:** 30-minute refresh leaves additional time for processing and dashboard caching.
- **Complexity:** Scheduled summaries and freshness monitoring.
- **What gets harder:** Dashboard cache and refresh behavior must be tested.
