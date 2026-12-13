# Architecture board — Alpine Outdoor (SHP01)

**Manopriya Ragul · Monday 14 Dec preview · Wednesday 16 Dec board · 10 minutes + 5 Q&A**

## Slide 1 — Alpine Outdoor (0:30)
Cost-focused ocean freight. Explain goals: show current deployed platform, validation, and proposed multi-tenant redesign.

## Slide 2 — Launch targets and evidence (1:00)
15 minutes freshness; 55% on time per lane; budget $40. Simulated 68/72 = 94.44%, each lane 17/18. 7.2s publish-to-receipt; 103s manual dashboard refresh. Automatic E2E not yet proven.

## Slide 3 — V1 original architecture (1:30)
Open [V1 diagram](../architecture/alpine-original.md). One event: source → Pub/Sub → authenticated Cloud Run with Python → BigQuery → business dashboard. Separate Pub/Sub export stores raw JSONL; replay uses same stream. VPC/Private Google Access; alerts. Explain why managed instead of Kafka/GKE and Kappa instead of Lambda.

## Slide 4 — V1 cost from dollar zero (1:00)
$19.35 charges + $1.93 contingency = $21.28 vs $40. Paid dashboard $9, uptime $7.776, BQ scans $1.162, other gross $1.407. 3,000 events and 15,000 queries. No free allowance and no credit. [Full line items](../docs/cost-estimate.md).

## Slide 5 — V2 requirements (1:00)
25 shippers, 12,000 events/month (4× total), $15/shipper average, 1h Alpine freshness. Tenant separation, deletion <=30 days, fair API, availability and regional RPO, five engineers, rail CSV Mondays, benchmark daily.

## Slide 6 — V2 proposal architecture (2:00)
Open [new diagram](../docs/architecture/v2.md). Shared serverless pipeline, per-tenant topics/buckets/datasets, authorization and routing. Scheduled refresh 30 min, SFTP rail poll, daily aggregate benchmark, 15-min Belgium backups, gateway, CI/CD, staging. Target RPO <=1 hour, RTO <=2 hours and onboarding within one hour after approval. This is proposed, not deployed.

## Slide 7 — V2 cost and tradeoffs (1:15)
| Metric | Launch (1 shipper) | Redesign (25 shippers) |
|---|---:|---:|
| Gross list-price forecast | $19.35 | $271.97 |
| 10% reserve | $1.93 | $27.20 |
| Budgeted monthly total | **$21.28** | **$299.17** |
| Average per shipper including reserve | $21.28 | $11.97 |
| Budget cap | $40.00 | $375.00 ($15.00 average) |
| Headroom | $18.72 | $75.83 |
| Status | PASS (forecast) | PASS (proposal forecast) |

12,000 events, 75,000 API calls, 149,750 10-MiB BQ table touches, 26 paid seats. 26th shipper marginal $10.61 incl reserve. Extra licenses $9 gross; don't add idle clusters. Share infrastructure once.

## Slide 8 — Migration, priorities and decision (1:45)
Build foundation in staging, parallel replay and reconcile event IDs, canary Alpine, cut over only after checks, retain V1 rollback until acceptance. Steady-state parallel budget $320.45 including reserve before extraordinary migration work. Present V2 as proposal; use feedback before Dec 20. Biggest risk is tenant isolation and data loss during cutover.

## Five-minute Q&A rehearsal (professor's six question themes)
1. Walk an event end-to-end: publish, authenticate, validate, transform, insert, dedupe, view. Archive is independent; retry can duplicate physical rows but business metric is deduped.
2. Why Pub/Sub/Cloud Run/Kappa? Managed service, scale-to-zero, one reusable transformation. Tradeoff cold starts and less broker control.
3. What if launch load is 10×? Identify delivery lag/Cloud Run capacity and BigQuery scan costs; measure backlog age, max instances and query bytes, increase max/concurrency after load testing. 10× query volume alone adds approx $10.46 gross. Not a guarantee of equal latency.
4. What if the launch bill is 30% over budget? A $40 cap means a $52 bill, requiring at least $12 in monthly savings. Inspect actual billing SKUs first. If operational targets permit, reducing uptime checks from five to fifteen minutes saves about $5.18 gross but delays outage detection. Control redundant queries and non-production spending. These measures must be recalculated against the actual bill; do not remove raw archiving or security controls simply to meet the cap.
5. What changes for redesign? Identity-bound tenant data, shared compute, budget $299.17 / $11.97 average vs $375/$15, consistent no-free prices. Fair quotas and delete backup copies.
6. Riskiest change and rollback? Tenant routing and dual processing. Reconcile IDs, compare metrics and freshness, test access, canary, switch reads back to V1 if mismatch, retain raw archive. V2 proposal, not deployment.

## Monday preview verification
- Run Python calculator and confirm both forecasts with the professor.
- Confirm paid licensing, SFTP IP/identity assumptions and regional SKUs.
- Check GitHub Mermaid diagrams and report max 4 pages; practice 10 min.
- Capture existing demo screenshots; live demo optional, no production changes solely for board.
- Add actual board feedback before final hand-in Sunday 20 Dec.
