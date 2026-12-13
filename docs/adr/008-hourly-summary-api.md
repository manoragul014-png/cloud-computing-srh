# 008 — Hourly freshness and authenticated API

**Status:** Proposed — 13 December 2026

## Context
Alpine accepts 1h freshness and external API must be fair.

## Options
Query raw every request; half-hour summary; dedicated compute.

## Decision
Half-hour materialization, JWT gateway, tenant consumer quotas and bounded queries; keep separate tenant views.

## Consequences
- **Cost:** 149,750 query table touches cost $11.60 gross; gateway $0.225 gross.
- **Freshness:** 30-minute refresh leaves processing margin; verify cache.
- **Complexity:** Query budgets and quota monitoring.
- **What gets harder:** Noisy tenants, changing scan size, cache invalidation.
