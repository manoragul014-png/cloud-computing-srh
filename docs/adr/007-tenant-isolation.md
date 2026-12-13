# ADR 007: Tenant isolation and lifecycle

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

25 shippers, four times total event volume, $375 monthly cap and deletion within 30 days.

## Options considered
1. **Option 1:** Separate infrastructure for every shipper.
2. **Option 2:** Shared tables with row-level filters.
3. **Option 3:** Shared compute with isolated tenant data resources.

## Decision
Option 3. Share Cloud Run but isolate tenant topics, buckets, datasets and access permissions. Automate onboarding using Terraform and target one hour after approval. Verify deletion from both regions within 30 days.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** Shared infrastructure avoids per-tenant idle compute. The 26th shipper adds $10.61 including reserve.
- **Freshness:** Measure freshness separately for each shipper.
- **Complexity:** Tenant-aware routing, IAM and automated onboarding.
- **What gets harder:** Permission isolation and verification of complete deletion.
