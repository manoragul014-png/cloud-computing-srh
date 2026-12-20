# Impact of the evolution brief

Launch customer: Alpine Outdoor (SHP01)

## Requirement by requirement

| Requirement | What it touches in today's platform | Keep / change / add / remove | Priority |
|---|---|---|---|
| 25 shippers; 4× total workload | Single-tenant filter, topic, dataset, archive, processor | Keep Kappa; change routing, topic, dataset and bucket per tenant; add identity-bound IAM; shared compute | Now |
| Tenant onboarding, isolation and deletion within 30 days | Hard-coded SHP01 and archive | Add tenant Terraform module with one-hour onboarding target, offboarding runbook and deletion evidence for both regions; prevent cross-tenant access | Now |
| Half-budget shared cost; Alpine $15 per tenant / $375 total; marginal 26th | Cost model, dashboard, refresh policy | Change $40 launch to $375 pooled redesign, 1-hour freshness; pay from first unit; calculate marginal cost | Now |
| 99.5% service availability, zone resilience and regional RPO <= 1 hour | Cloud Run, raw archive, BigQuery | Keep regional managed services; add 15-minute EU cross-region backup, watermark, two-hour regional RTO target, restore and failover runbook | Now |
| Five engineers, staging, remote state, CI/CD, on-call | Terraform reference and deploy script | Add reviewed CI/CD, separate staging project/SA, protected state, alerts and incident ownership | Now |
| Authenticated fair external API | Existing private pipeline and dashboard | Add API Gateway JWT, consumer quotas, tenant mapping, bounded BigQuery queries | Now |
| Daily privacy-safe carrier comparison | Existing business metrics | Add aggregate-only daily benchmark, minimum cohort and suppression | Now |
| Alpine hourly freshness | V1 15-min target | Change summary refresh to 30 minutes; stop frequent dashboard queries; Alpine loses its 15-minute freshness target; test 60-min display SLA | Now |
| Monday rail SFTP CSV, CNCKG–DEDUI and CNWUH–DEHAM | Ocean-only validation/schema | Add scheduled poller, host-key verification, canonical event transform and file-level idempotency | Now |
| Dedicated cluster, persistent workers or hot DR | Serverless compute | Do not add without measured need | Push back |
| Extra paid seats, static SFTP IP, warm capacity | Dashboard, networking, Cloud Run | Add only if contract or measured SLO requires and updated model fits | Later |

## Where the requirements pull against each other

- Freshness vs cost: 30-minute materialization leaves 30 minutes for processing/refresh. Verify actual cache; no blanket "real-time" claim. Keep V1 15-minute target until cutover.
- Isolation vs shared cost: per-tenant logical boundary and IAM-scoped access, shared autoscaling processor and control plane. Test cross-tenant leakage, including backups and dashboards.
- Deletion vs regional recovery: copy per tenant; offboard both regions and disable recreation. Soft-delete & time-travel tails must expire within 30 days. No retention lock.
- Reliability (shipment on-time rate) vs platform availability: analytics measure carrier performance; cloud availability does not improve physical shipping on-time rate.
- Bonus features vs cost: paid dashboard seats dominate; $299.17 forecast under $375 before any additions. Do not spend unused headroom without requirements.

See [V2 architecture](../architecture/v2.md), [cost estimate](../cost-estimate.md) and [migration plan](migration-plan.md).
