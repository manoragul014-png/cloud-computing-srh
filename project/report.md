# Project report (max 4 pages)

## 1. Architecture and why

My launch customer is Alpine Outdoor (SHP01), a cost-focused ocean freight shipper with four lanes, 15-minute freshness, at least 55% on-time shipments on every lane and a revised $40 monthly cloud budget. I chose a Kappa-style processing path using Pub/Sub authenticated push to Python on Cloud Run. An independent Cloud Storage subscription stores raw JSONL for controlled replay. Cloud Run transforms validated events and inserts BigQuery records over Direct VPC egress/private Google access. BigQuery's business dashboard view deduplicates shipment IDs and computes per-lane reliability. Data Studio displays the results. Cloud Monitoring and Billing support operations. See [V1 diagram](../architecture/alpine-original.md). Raw events are simulated, not live carrier data.

## 2. Service choices and tradeoffs

Pub/Sub removes the operational responsibility of Kafka brokers. Cloud Run scales to zero instead of continuously paying for GKE, Dataflow or Spark at this small workload; cold starts and retries are the tradeoff. Kappa uses one business transformation for live and replay events, unlike duplicated Lambda batch/stream paths. BigQuery on demand avoids prepaid capacity; partition pruning and scan limits control query spend. Raw storage preserves evidence and replay, while 30-day analytical partitions constrain active data volume. At-least-once delivery can create duplicate physical rows; unique business IDs avoid double-counting. Terraform in the repository is a validated reference, not evidence of a fully applied reproducible deployment.

## 3. What I tried, what failed, what I changed

I tested the pipeline and shipment-classification rule. Earlier results used a stricter rule; corrected Python and SQL classify arrivals on time if no more than 24 hours after schedule. Archived 12 test events and replayed them; duplicate physical records did not inflate unique business metrics. The manual dashboard refresh test demonstrated 103 seconds, but I still need automated end-to-end freshness measurement. Workshop experiments with dedicated compute incurred costs not directly attributable to Alpine. I chose request-based managed compute rather than keeping a cluster running. Nine unit tests passed. See [reliability evidence](../docs/alpine-reliability-validation.md), [freshness evidence](../docs/alpine-freshness-validation.md), and [code/demo](alpine-final/README.md).

## 4. Meeting the targets: freshness, reliability, budget

| Target | Result / evidence | Status |
|---|---|---|
| 15 min freshness | 7.2 s maximum reported publish-to-receipt; 103 s earlier manual end-to-end dashboard refresh | Demonstrated manually; automatic unverified |
| 55% reliability each lane | 68/72 simulated unique shipments (94.44%); 17/18 (94.44%) on each of four lanes | Pass on simulated data only |
| $40/mo | 3,000 events, 15,000 queries, Frankfurt; $19.35 gross + $1.93 reserve = $21.28, headroom $18.72 | Forecast pass; no free quotas deducted; not measured bill |

Price model includes one paid dashboard seat (demo standard edition), uptime probes, gross compute, storage, messaging, query, logging, monitoring, build, registry and networking. Full [line items and calculator](../docs/cost-estimate.md). Historical shared workshop spend is not the production forecast. The architecture measures actual shipment reliability; cannot guarantee physical transportation.

## 5. The redesign

Proposal for 25 shippers with four times V1 total volume; Alpine accepts hourly freshness and a $15 average cap ($375 total). Keep Kappa, shared Cloud Run and Pub/Sub managed services. Add identity-bound tenant routing with per-tenant raw/analytical datasets and deletion within 30 days; half-hour summary refresh; authenticated quota-controlled API; Monday SFTP rail poller; daily suppressed aggregate benchmark; staging/CI/CD/remote state for five engineers; 15-minute backup to Belgium, restore drills and 99.5% monthly availability target, regional RPO <=1 hour and proposed RTO <=2 hours. Target onboarding within one hour after approval; both recovery and onboarding require testing. See [V2 diagram](../docs/architecture/v2.md), [impact/priorities](../docs/redesign/impact.md), [ADRs](../docs/adr/), and [migration plan](../docs/redesign/migration-plan.md). Gross monthly estimate $271.97 plus $27.20 reserve = $299.17 ($11.97 per tenant) against $375. Marginal 26th $10.61 with reserve. Biggest risk is tenant leakage or incomplete data migration, not raw compute. Run V1 and V2 in parallel, reconcile unique IDs and revert reads if mismatches occur. One full overlap month is estimated at $320.45 before extraordinary migration costs. Prioritize mandatory controls and defer dedicated clusters or always-running recovery infrastructure. All V2 claims are proposed, not deployed; validate licensing, measured freshness, isolation, restore and real workload. Monday 14 Dec preview, Wednesday 16 Dec board, Sunday 20 Dec final report after feedback.
