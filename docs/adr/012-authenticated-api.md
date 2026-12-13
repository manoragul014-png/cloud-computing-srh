# ADR 012: Authenticated and fair shipper API

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

Shippers require access to their own shipment status and reliability without affecting other tenants.

## Options considered
1. **Option 1:** Direct BigQuery access for external clients.
2. **Option 2:** Dedicated API infrastructure for every tenant.
3. **Option 3:** Shared API Gateway and Cloud Run query service.

## Decision
Option 3. Validate JWTs, bind verified tenant identities, use tenant-specific quota consumer projects and enforce bounded queries and access controls.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** 75,000 API Gateway calls at $3 per million cost $0.225 gross. Compute and queries are priced separately.
- **Freshness:** Return bounded tenant-specific results and monitor latency.
- **Complexity:** Authentication, quota configuration and negative access tests.
- **What gets harder:** Noisy tenants and cross-tenant authorization errors.
