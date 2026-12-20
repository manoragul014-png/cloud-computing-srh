# Cost estimate — Alpine Outdoor (SHP01)

**13 December 2026 · USD · 30-day planning month · no free allowances or discounts.**

Launch cap $40/month; redesign cap $375/month across 25 shippers ($15 average, not $20); V2 freshness 1 hour vs V1 15 minutes. Every positive-price SKU is charged from its first unit; no credit, trial, always-free threshold, or discount is deducted. Use whole-month license and scheduler rates (conservative). Values are forecasts, not an invoice or measured production volumes. Tax, salaries and external carrier SFTP/IdP contract costs excluded from the cloud-resource cap; the latter must be confirmed. Public region selector data for Frankfurt Cloud Run, BigQuery and Storage are corroborated by regional price snapshots below; recheck the SKU list in Cloud Billing before actual production commitment.

## Comparison

| Metric | Launch (1 shipper) | Redesign (25 shippers) |
|---|---:|---:|
| Gross list-price forecast | $19.35 | $271.97 |
| 10% reserve | $1.93 | $27.20 |
| Budgeted monthly total | **$21.28** | **$299.17** |
| Average per shipper including reserve | $21.28 | $11.97 |
| Budget cap | $40.00 | $375.00 ($15.00 average) |
| Headroom | $18.72 | $75.83 |
| Status | PASS (forecast) | PASS (proposal forecast) |

26th shipper at same average workload: gross incremental $9.65, budgeted incremental $10.61 (including extra paid dashboard seat). Fixed services do not multiply. Gross 26-tenant forecast $281.62, with reserve $309.78. This is a sensitivity, not a change to the 25-tenant cap.

## V1 workload

Retain the original planning baseline: 100 events/day x 30 = 3,000 events; 1 KiB payload, 2 KiB billable Pub/Sub envelope (metadata and minimum billing included conservatively); 3,300 authenticated push requests including 10% retries; 3,000 independent archive deliveries. One vCPU, 256 MiB, 2 s per delivery, min=0, max=2, concurrency=4; startup/shutdown allowance 2,000 vCPU-s (treated as 2,000 instance-seconds conservatively). Add 25,920 uptime probe requests at 0.1 s (3 checkers x 288/day x 30); 15,000 queries (500/day), 10 MiB per underlying table touch (dry run 10,164 bytes on 10 Dec; not equal to bytes billed). Forecast average logical BQ storage 0.05 GiB; 1 KiB per successful legacy insert charged on all pushes. Raw storage 0.1 GiB-month supports 12-month 36,000-event archive plus metadata, soft-delete tail and build source; this lifecycle is a production assumption, not yet configured. Budget 3,100 Class A, 300 Class B operations, 2 GiB image storage, 60 build minutes, 0.25 GiB logs, 1 MiB custom metrics, 20,000 API time-series reads, 0.25 GiB paid internet egress. One paid Data Studio Pro seat; the existing demo uses standard edition, conversion to paid seat is cost-model assumption not implementation.

| Service and region/tier | Monthly billed quantity | Public unit rate (USD) | Monthly USD | Basis |
|---|---:|---:|---:|---|
| Cloud Run active CPU — Frankfurt T2 | 11,192 vCPU-s | $0.0000336 / vCPU-s | 0.376051 | 1 vCPU; includes 10% push retries, health checks, scheduled work, startup/shutdown buffer |
| Cloud Run active memory — Frankfurt T2 | 2,798 GiB-s | $0.0000035 / GiB-s | 0.009793 | 256 MiB, same conservative billed time as CPU |
| Cloud Run requests — Frankfurt | 0.02922 million req | $0.4 / million req | 0.011688 | all requests incl. probes and scheduled endpoints |
| Pub/Sub publish | 0.0000055879 TiB | $40 / TiB | 0.000224 | 2 KiB billed envelope per published event |
| Pub/Sub push delivery | 0.0000061467 TiB | $40 / TiB | 0.000246 | 2 KiB per delivery, 10% retry allowance |
| Pub/Sub GCS export subscription | 0.0000055879 TiB | $50 / TiB | 0.000279 | one export per event, 2 KiB envelope |
| Pub/Sub retained/backlog storage | 0.025 GiB-month | $0.27 / GiB-month | 0.006750 | conservative billable backlog beyond 24 h; normal acknowledgments reduce this |
| BigQuery on-demand queries — Frankfurt | 0.143051 TiB | $8.125 / TiB | 1.162291 | 10 MiB minimum per table touch; assumes scans stay below minimum; no cache assumed |
| BigQuery active logical storage — Frankfurt | 0.05 GiB-month | $0.023 / GiB-month | 0.001150 | budgeted average including derived tables; 30-day facts |
| BigQuery legacy streaming | 0.016113 200 MiB | $0.01 / 200 MiB | 0.000161 | 1 KiB each successful insert, conservatively all deliveries insert |
| Cloud Storage standard primary — Frankfurt | 0.1 GiB-month | $0.023 / GiB-month | 0.002300 | 12 months raw incl. envelope, lifecycle tail/metadata/state/build artefacts |
| Cloud Storage Class A primary | 3.1 1,000 ops | $0.005 / 1,000 ops | 0.015500 | one object per event upper bound, plus listings/state/build ops |
| Cloud Storage Class B primary | 0.3 1,000 ops | $0.0004 / 1,000 ops | 0.000120 | replay, copies, state reads |
| Artifact Registry — regional standard | 2 GiB-month | $0.1 / GiB-month | 0.200000 | container images; primary + recovery/staging images included |
| Cloud Build default e2-standard-2 — Frankfurt | 60 build min | $0.006 / build min | 0.360000 | CI/CD including staging and recovery builds |
| Cloud Logging — standard ingestion | 0.25 GiB | $0.5 / GiB | 0.125000 | application, build, platform, audit logs; 30-day retention |
| Cloud Monitoring billable metric ingestion | 1 MiB | $0.258 / MiB | 0.258000 | custom telemetry; built-in metrics have no separate SKU |
| Cloud Monitoring API read | 0.02 million time series | $0.5 / million time series | 0.010000 | dashboard and operational reads |
| Cloud Monitoring uptime probes | 25.92 1,000 checks | $0.3 / 1,000 checks | 7.776000 | 3 locations x 5-min interval x 30 days, 1 launch or 2 redesign endpoints |
| Internet outbound premium — Europe | 0.25 GiB | $0.12 / GiB | 0.030000 | API/dashboard response and deployment transfer estimate; no quota deducted |
| Data Studio Pro — paid project subscription | 1 seat-month | $9 / seat-month | 9.000000 | 1 launch named seat; redesign one per shipper plus one author, shared project |
| **Gross list-price subtotal** | | | **$19.35** | Sum unrounded costs |
| Planning reserve (10%; not a billed SKU) | | | **$1.93** | Uncertainty buffer |
| **Budgeted total** | | | **$21.28** | |
| **Cap / headroom** | | | **$40.00 / $18.72** | PASS under assumptions |


## V2 workload and unit pricing — 25 shippers total, not 25 copies of V1

12,000 normalized events/month (4× launch total; 11,600 ocean/other and 400 rail assumed), 480 per tenant average, 13,200 push requests with retries. Separate authenticated tenant routing and raw buckets/datasets, shared processors and deployment; all 25 tenant archives, separate EU backup copies and staging are included. Cloud Run stays request-based with zero minimum. 75,000 authenticated external API requests (100/day x 25 x 30) at 1 s; 51,840 health probes (2 endpoints x 3 checkers x 288/day x 30), 0.1 s each; 1,440 half-hour refresh requests, 2 + 0.1 x 25 seconds each; 2,880 15-minute copy requests, 1 + 0.1 x 25 seconds each; 480 rail polls (up to 5 Mondays x 96), 4 s each; 30 benchmark executions, 3 s each; 10,000 startup/shutdown vCPU-s. These are budget inputs, not load-test observations. Total compute 135,154 vCPU-s and 33,788.5 GiB-s. Queries: 36,000 summary refresh table touches + 36,000 dashboard reads + 75,000 API reads + 750 benchmark tenant-table touches + 2,000 staging/test touches = 149,750 x 10 MiB = 1.428127 TiB. BQ partitioning and query maximum-bytes-billed enforce scan boundaries; actual scans may exceed minimum if queries or joins change. Primary raw/state/build storage 1.10 GiB-month; backup 1.00 GiB-month; 86,000 primary Class A includes 72,000 listings (25 x 2,880), one archive object per event and 2,000 state/build ops; 16,000 primary Class B; 14,000 backup Class A, 1,000 B; 1 GiB inter-region transfer including restore drill. 26 paid project seats (25 tenants + one author, five engineers use GCP IAM, not five extra Pro seats). 6 GiB registry incl. regional recovery images; 300 CI/CD build minutes; 2 GiB logs, 4 MiB custom metrics; 100,000 time series reads; 2 GiB internet outbound; 4 scheduler jobs; 2 secrets/versions; 960 accesses. Shared services billed once.

| Service and region/tier | Monthly billed quantity | Public unit rate (USD) | Monthly USD | Basis |
|---|---:|---:|---:|---|
| Cloud Run active CPU — Frankfurt T2 | 135,154 vCPU-s | $0.0000336 / vCPU-s | 4.541174 | 1 vCPU; includes 10% push retries, health checks, scheduled work, startup/shutdown buffer |
| Cloud Run active memory — Frankfurt T2 | 33,788.5 GiB-s | $0.0000035 / GiB-s | 0.118260 | 256 MiB, same conservative billed time as CPU |
| Cloud Run requests — Frankfurt | 0.14487 million req | $0.4 / million req | 0.057948 | all requests incl. probes and scheduled endpoints |
| Pub/Sub publish | 0.0000223517 TiB | $40 / TiB | 0.000894 | 2 KiB billed envelope per published event |
| Pub/Sub push delivery | 0.0000245869 TiB | $40 / TiB | 0.000983 | 2 KiB per delivery, 10% retry allowance |
| Pub/Sub GCS export subscription | 0.0000223517 TiB | $50 / TiB | 0.001118 | one export per event, 2 KiB envelope |
| Pub/Sub retained/backlog storage | 0.1 GiB-month | $0.27 / GiB-month | 0.027000 | conservative billable backlog beyond 24 h; normal acknowledgments reduce this |
| BigQuery on-demand queries — Frankfurt | 1.428127 TiB | $8.125 / TiB | 11.603534 | 10 MiB minimum per table touch; assumes scans stay below minimum; no cache assumed |
| BigQuery active logical storage — Frankfurt | 1.25 GiB-month | $0.023 / GiB-month | 0.028750 | budgeted average including derived tables; 30-day facts |
| BigQuery legacy streaming | 0.064453 200 MiB | $0.01 / 200 MiB | 0.000645 | 1 KiB each successful insert, conservatively all deliveries insert |
| Cloud Storage standard primary — Frankfurt | 1.1 GiB-month | $0.023 / GiB-month | 0.025300 | 12 months raw incl. envelope, lifecycle tail/metadata/state/build artefacts |
| Cloud Storage Class A primary | 86 1,000 ops | $0.005 / 1,000 ops | 0.430000 | one object per event upper bound, plus listings/state/build ops |
| Cloud Storage Class B primary | 16 1,000 ops | $0.0004 / 1,000 ops | 0.006400 | replay, copies, state reads |
| Cloud Storage standard backup — Belgium | 1 GiB-month | $0.02 / GiB-month | 0.020000 | independent per-tenant backup buckets; 12 months before expiry |
| Cloud Storage Class A backup | 14 1,000 ops | $0.005 / 1,000 ops | 0.070000 | copy objects, delete/list overhead |
| Cloud Storage Class B backup | 1 1,000 ops | $0.0004 / 1,000 ops | 0.000400 | restore-read tests |
| GCS European inter-region transfer | 1 GiB | $0.02 / GiB | 0.020000 | replication plus restore drills; includes headroom |
| Artifact Registry — regional standard | 6 GiB-month | $0.1 / GiB-month | 0.600000 | container images; primary + recovery/staging images included |
| Cloud Build default e2-standard-2 — Frankfurt | 300 build min | $0.006 / build min | 1.800000 | CI/CD including staging and recovery builds |
| Cloud Logging — standard ingestion | 2 GiB | $0.5 / GiB | 1.000000 | application, build, platform, audit logs; 30-day retention |
| Cloud Monitoring billable metric ingestion | 4 MiB | $0.258 / MiB | 1.032000 | custom telemetry; built-in metrics have no separate SKU |
| Cloud Monitoring API read | 0.1 million time series | $0.5 / million time series | 0.050000 | dashboard and operational reads |
| Cloud Monitoring uptime probes | 51.84 1,000 checks | $0.3 / 1,000 checks | 15.552000 | 3 locations x 5-min interval x 30 days, 1 launch or 2 redesign endpoints |
| Internet outbound premium — Europe | 2 GiB | $0.12 / GiB | 0.240000 | API/dashboard response and deployment transfer estimate; no quota deducted |
| Data Studio Pro — paid project subscription | 26 seat-month | $9 / seat-month | 234.000000 | 1 launch named seat; redesign one per shipper plus one author, shared project |
| API Gateway — standard | 0.075 million calls | $3 / million calls | 0.225000 | all authenticated calls at first paid tier |
| Cloud Scheduler — standard | 4 job-month | $0.1 / job-month | 0.400000 | refresh, replica, rail ingest, benchmark |
| Secret Manager active versions | 2 version-location-month | $0.06 / version-location-month | 0.120000 | SFTP credential + host key config, one location each |
| Secret Manager access | 0.096 10,000 access ops | $0.03 / 10,000 access ops | 0.002880 | read both secrets on each poll |
| **Gross list-price subtotal** | | | **$271.97** | Sum unrounded costs |
| Planning reserve (10%; not a billed SKU) | | | **$27.20** | Uncertainty buffer |
| **Budgeted total** | | | **$299.17** | |
| **Cap / headroom** | | | **$375.00 / $75.83** | PASS under assumptions |


## Price sources and cost boundaries

- run: https://cloud.google.com/run/pricing
- runRegional: https://costfluent.com/handbook/google-cloud/cloud-run-and-cloud-run-functions-pricing
- pub: https://cloud.google.com/pubsub/pricing
- bq: https://cloud.google.com/bigquery/pricing
- bqRegional: https://tecyfy.com/data-engineering/bigquery-cost/europe-west3
- storage: https://cloud.google.com/storage/pricing
- storageRegional: https://costfluent.com/tools/storage/gcp/europe-west3
- ar: https://cloud.google.com/artifact-registry/pricing
- build: https://cloud.google.com/build/pricing-update?hl=en
- obs: https://cloud.google.com/products/observability/pricing
- net: https://cloud.google.com/vpc/network-pricing
- studio: https://cloud.google.com/data-studio
- scheduler: https://cloud.google.com/scheduler/pricing
- secret: https://cloud.google.com/secret-manager/pricing
- gateway: https://cloud.google.com/api-gateway/pricing

- Frankfurt Cloud Run request CPU $0.0000336/vCPU-s, memory $0.0000035/GiB-s and $0.40/M requests; use regional Tier 2. Frankfurt BigQuery $8.125/TiB (regional snapshot rounds to $8.13), $0.023/GiB-month active logical; storage Frankfurt $0.023/GiB-month, Belgium $0.020/GiB-month. Confirm exact regional SKUs before production. Rates above use USD and binary GiB/TiB units; rates for operations expressed per stated billing unit.
- Same-region eligible traffic, ingress, IAM/VPC control plane, billing alerts, built-in platform metrics and normal first 30 days of log retention have no separate positive list-price SKU. No quota is being deducted. No always-on VM, GKE, Kafka, Dataflow, Dataproc, Cloud NAT, VPN, load balancer, dedicated BQ capacity, premium vulnerability scanning or paid support purchased. Direct VPC egress and private Google access V1; V2 SFTP poller uses default internet outbound, assumes provider does not require fixed source IP. If it does, model NAT and static address separately before committing. Artifact transfers and image storage are included; no extra disk requested.
- Benchmarking and API use existing contracted identity provider with tenant JWT claims and tenant-specific gateway consumer projects/keys for quotas; identity provider subscription is not included in GCP bill. Confirm entitlement, API quota implementation and dashboard licensing with professor; if extra seats required $9/seat/month gross. With current reserve, 7 extra paid seats fit ($69.30 with reserve), 8 do not ($79.20).
- Model uses no extra billing for standard IAM, budget alerts or service management calls with no separate paid SKU. Uptime checks are positively priced from first check; Cloud Monitoring alert policy fee scheduled for Sep 2027 is not billed in Dec 2026. Logging retention fixed at 30 days. Price for networking depends on actual destination; assumed European premium outbound. Actual data location of archival bucket should be verified before using same-region transfer assumption.

## Priorities and sensitivities

- **Now / launch:** retain Pub/Sub authenticated push, raw export, serverless Cloud Run, partitioned BigQuery, paid dashboard plan, alerts and freshness monitoring; enforce query scan limits; test automatic end-to-end dashboard freshness. No always-on compute needed. A 10× launch query volume alone adds $10.46 gross; budgeted total becomes $32.79 before any other workload increases.
- **Now / redesign proposal:** require tenant isolation/offboarding, fair authenticated API, hourly freshness, 99.5% availability design, regional RPO <= 1h, rail SFTP, daily aggregate benchmark, CI/CD and recovery drill. Do these as phased changes; not implemented or verified yet. Onboard the 26th only after recalculating actual contract and cap; extra seat plus variable compute/query/storage is not a full copy of infrastructure.
- **Later:** paid additional dashboard users only after confirmed demand and budget; fixed SFTP IP if partner requires it, hot regional failover or warm instances only if measurements justify them. Reserve is not spending; use alerts and monthly rate checks.
- **Not now:** continuously running GKE/Kafka/Dataflow/Spark, dedicated warehouses, unbounded dashboard refresh and per-tenant full infrastructure stacks. No added features just to consume extra budget.

## Workshop bill is separate

Historical billing report (16 Nov–9 Dec, shared student project): EUR 76.98 gross, EUR 38.92 reported after savings excluding promotional credits (Compute Engine EUR 36.11, Dataflow EUR 0.31, BQ EUR 0.02, Storage EUR 0.02, Monitoring EUR 2.47; other services zero or absent in snapshot; rounding). Earlier filtered 10 Dec snapshot EUR 0.03 was incomplete. These are not Alpine-only monthly costs, and the EUR 20 alert is not a USD cap. Earlier $7.25 allocation (including $3 contingency) is superseded by this no-free forecast. No claim of billing validation. Budget alerts notify; they do not hard-stop spend.

## Reproduce

Run `python3 docs/cost-model.py` from repo root; inputs in `docs/cost-inputs.json`. The script multiplies the quantities by the listed unit rates, without free offsets, and tests totals plus reserve against caps. Edit assumptions before production.
