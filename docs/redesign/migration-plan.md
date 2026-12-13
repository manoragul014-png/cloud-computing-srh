# Migration plan — V1 to V2

| Phase | Change | What stays running | How we know it works | Undo / rollback |
|---|---|---|---|---|
| 0 — baseline | Save V1 code/tag, export schema, inventory archived event IDs, dry-run Terraform and capture dashboard evidence | All of V1 | 72 simulated shipments, 68 on time, four lanes 17/18, 9 tests; record watermark | Restore prior Git tag; no data deletion |
| 1 — foundation | Stage tenant module, isolated datasets/buckets, CI/CD, remote state, authenticated identities, region backup | V1 unchanged | Negative IAM tests; staging synthetic events; restore drill, compare checksums | Disable new services; leave V1 and snapshots intact |
| 2 — dual processing | Add independent subscription or controlled replay from V1 archive to V2, same canonical IDs; preserve original event time | V1 dashboards and consumers | Reconcile unique IDs, per-lane counts, delay rule, late/duplicate events and missing pre-archive data | Stop V2 subscription/replay, keep V1 authoritative |
| 3 — canary | Onboard Alpine tenant first, rail parser in staging, API and 30-min summary, 15-min DR copy; run tests | V1 remains read and write path | Measure freshness automatically and quota isolation; verify rail file checksum and replay; DR watermark < 1 h | Switch dashboard/API reads back to V1; retain journal |
| 4 — cutover | Route Alpine reads to V2 after board-approved acceptance; migrate other tenants in waves; keep original stream until all IDs reconciled | V1 available in parallel for rollback window | Tenant-level results, 99.5% availability observation, restore and 30-day deletion drill, cost forecasts tested against actual metering | Revert read routing and continue V1 consumption; replay missing IDs from raw |
| 5 — retirement | After agreed acceptance window, disable duplicate V1 consumer, retain agreed raw/recovery evidence, remove unnecessary resources | V2 service | No missing IDs; no tenant data copied back; updated cost alert and runbook | Restore V1 only from allowed retained data; never restore deleted tenant |

## Data, overlap cost and operational risk

V1 archive begins at its export subscription creation; identify earlier events from existing BigQuery records and mark gaps. Never claim complete historical backup if unavailable. Deduplicate by tenant + event ID; preserve source file hash/row ID for rail. Most dangerous step is dual-write/cutover: use watermarks, counts, business assertions and retained raw IDs, not just HTTP 200. Keep old read path until signed acceptance.

Steady-state V1 budgeted $21.28, V2 $299.17. One month of full parallel operation with both reserves: $320.45, below $375 by $54.55 (upper-bound same workload, no additional migration backfill beyond modeled logs/storage; separately estimate large replays or extra licenses). Do not double-count shared services if reused. Limit overlap to agreed period. Never apply unreviewed Terraform to production or delete raw data to save money. Board approval is for proposal; only perform production change after evidence.
