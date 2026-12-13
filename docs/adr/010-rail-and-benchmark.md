# 010 — Rail normalization and benchmarking

**Status:** Proposed — 13 December 2026

## Context
Monday rail files and daily privacy-safe carrier statistics.

## Options
Separate batch pipeline; normalize into shared stream.

## Decision
Scheduled SFTP poll, verified host key and file hash; publish normalized IDs, dedupe; suppress benchmark groups with fewer than five shippers.

## Consequences
- **Cost:** Scheduler and secret accesses plus compute and queries priced; no new cluster.
- **Freshness:** Poll every 15 min Mondays; measure from file availability.
- **Complexity:** New schema, quarantine and privacy tests.
- **What gets harder:** Late/malformed files and small cohorts.
