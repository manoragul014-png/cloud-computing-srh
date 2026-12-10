# Cost estimate

Launch customer: Alpine Outdoor (SHP01)
Monthly budget: $20 (configured as €20 in GCP)
Freshness target: 15 minutes
Project: mano-515116

## What you've spent so far

Source: Google Cloud Billing → Reports
Period: 16 November 2026 to 9 December 2026
Grouped by: Service
Promotional credits: Excluded
Currency: EUR

| Service | Spent so far | What it was |
|---|---:|---|
| Compute Engine | €36.11 | Virtual machines and Kubernetes worker nodes |
| Kubernetes Engine | €0.00 | Kubernetes cluster management, covered by remaining savings |
| Dataflow | €0.31 | Streaming data processing |
| Dataproc | Not listed | Spark-based batch processing |
| BigQuery | €0.02 | Data storage and analytical SQL queries |
| Cloud Storage | €0.02 | Storage of raw freight data and other files |
| Pub/Sub | €0.00 | Event ingestion and messaging |
| App Engine | Not listed | Application hosting |
| Cloud Monitoring | €2.47 | Infrastructure and pipeline monitoring |
| Networking | €0.00 | Network usage, covered by remaining savings |
| **Total** | **€38.92** | Reported cost excluding promotional credits |

Note: The total usage cost before savings was €76.98.
The reported subtotal after excluding promotional credits
was €38.92. Minor rounding differences may occur.

### Findings

- Compute Engine was the largest expense, accounting
  for approximately 92.8% of the reported cost.
- The workshop expenditure already exceeds the
  configured monthly customer budget of €20 by €18.92.
- Alpine Outdoor is a cost-focused customer, so reducing
  unnecessary infrastructure usage is important.
- A production platform requires further cost estimation
  because it must operate continuously.

## What it would cost for a month in production

The final Alpine Outdoor platform uses managed,
event-driven Google Cloud services instead of
continuously running dedicated processing servers.

The platform is designed to remain available
throughout the month, approximately 730 hours.

Cloud Run uses request-based processing with
zero minimum instances, so continuous platform
availability does not require continuous
compute allocation.

### Production Workload Assumptions

| Parameter | Assumption |
|---|---|
| Customer | Alpine Outdoor (SHP01) |
| Shipping lanes | 4 |
| Daily shipment events | 100 |
| Monthly shipment events | 3,000 |
| Average event size | 1 KiB |
| Cloud Run billable time per event | 2 seconds |
| Cloud Run CPU | 1 vCPU |
| Cloud Run memory | 256 MiB |
| Minimum instances | 0 |
| Maximum instances per revision | 2 |
| BigQuery retention | 30 days |
| Raw archive planning horizon | 12 months |
| Daily analytical queries | 500 |
| Monthly analytical queries | 15,000 |
| Region | europe-west3 |
| Currency | USD |

These assumptions are used for production cost
planning because actual production event volumes
were not specified in the project brief.

The archive planning horizon is not a configured
Cloud Storage lifecycle policy.

### BigQuery Cost Validation

A BigQuery dry run was executed successfully on
10 December 2026 against the business_dashboard view.

Observed query data processed: 10,164 bytes.

BigQuery applies a minimum billing quantity of
10 MiB per referenced table and query.

Estimated monthly analytical usage:

- 500 queries per day
- 15,000 queries per month
- 150,000 MiB monthly billable data
- Approximately 0.143 TiB per month
- Reference query price: $6.25 per TiB
- Estimated query cost before free tier: $0.89

A conservative monthly allocation of $1.50
is included for analytical queries.

This is a planning estimate based on one underlying
table and the assumed query frequency.

Actual production query usage and regional pricing
may differ from the estimation.

### Estimated Monthly Production Cost

| Service | Estimation basis | Monthly allocation (USD) |
|---|---|---:|
| Cloud Run | 3,000 requests, approximately 6,000 billable seconds, with startup allowance | $0.30 |
| Pub/Sub | 3,000 events, push delivery and archive export | $0.05 |
| BigQuery storage and ingestion | Small partitioned dataset and streaming inserts | $0.05 |
| BigQuery queries | 15,000 monthly analytical queries | $1.50 |
| Cloud Storage | Raw archives and storage operations | $0.15 |
| Artifact Registry | Up to 2 GiB of container images | $0.20 |
| Cloud Build | Occasional application deployments | $0.50 |
| Cloud Monitoring and Logging | Low-volume operational telemetry allowance | $1.00 |
| Networking | Low-volume data transfer allowance | $0.50 |
| Google Data Studio | Standard edition | $0.00 |
| Contingency | Unexpected usage and pricing variation | $3.00 |
| **Total** | | **$7.25** |

The amounts are rounded planning allocations,
not measured production charges or a formal
Google Cloud Pricing Calculator quotation.

Promotional trial credits have not been deducted.

## Against the Budget

| Metric | Value |
|---|---:|
| Customer monthly budget | $20.00 |
| Estimated monthly production cost | $7.25 |
| Remaining budget | $12.75 |
| Budget utilization | 36.25% |
| Remaining budget capacity | 63.75% |
| Estimated budget status | PASS |

The final architecture is estimated to operate
within Alpine Outdoor's monthly budget under
the stated workload assumptions.

Production billing must still be monitored to
confirm this estimate.

## Most Expensive Production Component

BigQuery analytical queries represent the largest
individual service allocation in this estimate.

Frequent dashboard queries may increase costs
as the volume of retained data grows.

BigQuery query optimization and controlled
dashboard refresh frequency are important
for maintaining the customer's budget.

## Cost Optimization Strategy

- Use Cloud Run with zero minimum instances.
- Limit unnecessary processing and retries.
- Avoid continuously running Kubernetes nodes.
- Avoid separate, continuously running batch
  and streaming processing clusters.
- Use partitioned BigQuery tables.
- Limit unnecessary dashboard queries.
- Configure appropriate archive lifecycle policies.
- Remove unused container images.
- Monitor logging and analytical query consumption.
- Configure monthly budget alerts.

## Customer Trade-Offs

Cloud Run scale-to-zero reduces idle compute
costs but can introduce cold-start latency.

Less frequent dashboard queries reduce analytical
costs but may affect data freshness.

Shorter analytical retention reduces storage
costs but limits immediate historical analysis.

Cloud Storage archiving provides a lower-cost
historical replay mechanism.

These trade-offs are appropriate for a
cost-focused customer with a 15-minute
freshness target, subject to further validation.

## Workshop Costs vs Production Costs

The previously reported workshop expenditure
of EUR 38.92 includes services used during the
course workshops.

Those costs are not directly attributable to the
final Alpine Outdoor architecture.

The 10 December billing snapshot showed a
filtered total of EUR 0.03, but it included
shared workshop resources and incomplete
same-day billing information.

Therefore, the snapshot cannot establish the
actual monthly production cost.

The production estimate of USD 7.25 is based
on the selected final architecture and stated
workload assumptions.

The configured EUR 20 billing alert is not
equivalent to a verified USD 20 spending limit.

## Pricing References

- https://cloud.google.com/run/pricing
- https://cloud.google.com/pubsub/pricing
- https://cloud.google.com/bigquery/pricing
- https://cloud.google.com/storage/pricing
- https://cloud.google.com/artifact-registry/pricing
- https://cloud.google.com/build/pricing
- https://cloud.google.com/products/observability/pricing

## Conclusion

The proposed serverless architecture provides
a cost-effective solution for Alpine Outdoor.

The estimated monthly operating cost is $7.25,
compared with the customer's $20 budget.

The estimate includes a $3.00 contingency.

The architecture satisfies the estimated budget
requirement under the assumed workload, while
the simulated validation demonstrates the
shipment reliability target and the freshness
target with manual dashboard refresh.

Actual production costs, automatic dashboard
freshness and production-scale service levels
remain to be validated.
