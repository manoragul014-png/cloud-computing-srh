# ADR 004: BigQuery for Storage and Analytics

## Status

Accepted

Date: 2026-12-10

## Context

Launch customer: Alpine Outdoor (SHP01).

- Monthly budget: $20
- Data freshness target: 15 minutes
- Shipment reliability target: 55% on every shipping lane
- Business focus: Cost efficiency
- Scope: Ocean freight monitoring

The platform requires a storage and analytics component
to store processed shipment events, calculate on-time
delivery percentages and provide business insights
through an interactive dashboard.

The current workload primarily involves structured
shipment records and SQL-based analytical queries.

## Options considered

1. **Google Cloud Storage (Sessions 1 and 2):**
   Provides object storage for raw data, CSV files,
   JSON files and historical archives.
   However, object storage alone does not provide
   the required SQL-based analytical capabilities.

2. **Google BigQuery (Session 2):**
   Provides a managed analytical data warehouse
   with SQL queries and integration with Google
   Data Studio.

   It supports structured data storage, aggregation
   and analytical reporting without managing
   dedicated database servers.

3. **Databricks (Session 9):**
   Provides lakehouse capabilities, distributed
   data processing and advanced analytics.

   These additional capabilities are not necessary
   for the current lightweight analytical workload
   and would introduce additional platform complexity.

## Decision

We selected Google BigQuery as the primary storage
and analytics component for Alpine Outdoor.

Processed shipment records are written directly
from Cloud Run into a BigQuery table.

A SQL view aggregates shipment information by
shipping lane and provides reliability metrics
for the business dashboard.

BigQuery was selected because it combines structured
data storage, SQL-based analytics and dashboard
integration within one managed service.

Databricks was not selected because the current
workload does not require advanced lakehouse or
distributed computing capabilities.

Cloud Storage alone was not selected because it
would require an additional analytical query engine.

Cloud Storage may be introduced separately for
raw event archiving and historical replay.

## Implementation

- Project: mano-515116
- Dataset: alpine_final
- Table: arrivals
- Analytical view: business_dashboard
- Data source: Cloud Run
- Query language: SQL
- Visualization: Google Data Studio

## Evidence

The deployed BigQuery solution produced the following simulated demonstration results:

- Total unique shipments: 48
- On-time shipments: 32
- Delayed shipments: 16
- Overall shipment reliability: 66.67%
- Reliability target: 55%
- Shipping lanes evaluated: 4
- Reliability result on every lane: PASS

The business dashboard successfully updated from 24 to 36 shipments during the initial streaming demonstration.

### Historical Event Storage

Google Cloud Storage was implemented as the historical raw event archive, while BigQuery remains the primary analytical data warehouse.

Configuration:

- Storage bucket: mano-515116-raw
- Region: europe-west3
- Storage class: Standard
- Archive path: alpine-final/raw/
- Pub/Sub archive subscription: alpine-ocean-archive
- File format: JSONL
- Maximum file batching duration: 60 seconds
- Public access prevention: Enforced
- Uniform bucket-level access: Enabled

The archive subscription automatically stores newly published shipment events without requiring a separate Dataflow or Dataproc processing job.

### Archive and Replay Validation

A controlled historical replay test was completed successfully.

| Metric | Observed result |
|---|---:|
| Original events archived | 12 |
| Archive files created during initial test | 8 |
| Unique archived event IDs | 12 |
| Events successfully replayed | 12 |
| BigQuery physical records after replay | 60 |
| Unique shipment events | 48 |
| Duplicate event rows | 12 |
| Business shipment count | 48 |
| Overall shipment reliability | 66.67% |

SQL-based deduplication prevented repeated shipment events from inflating business metrics.

These results demonstrate successful historical event storage, retrieval, replay, SQL aggregation and analytical integration at the tested workload.

The archive captures events published after its creation. Recovery of earlier unarchived events, production-scale retention and disaster recovery remain unvalidated.

The simulated reliability results do not prove that real-world shipping performance has improved.



## Consequences

- **Cost:** Cloud Storage provides usage-based historical event
storage without requiring dedicated storage servers.

The additional Pub/Sub archive subscription introduces
data export and Cloud Storage operation charges.

These costs must be included in the monthly production
cost estimate against the $20 customer budget.

- **Freshness:** Processed shipment records become
  available for analytical queries without waiting
  for a separate scheduled batch job. Dashboard
  caching may affect end-to-end freshness.

- **Complexity:** SQL views and native dashboard
  integration reduce application development
  and infrastructure management effort.

- **What gets harder:** Large historical workloads,
  inefficient queries and frequent dashboard
  refreshes may increase analytical costs.

  Partitioning, clustering and query optimization
  should be considered as data volumes increase.

Raw event archiving and controlled historical replay
have been implemented and successfully validated.

Production-scale retention, automated recovery and
monthly cost validation remain pending.

Databricks may be reconsidered if future requirements
introduce advanced lakehouse analytics, machine
learning or complex distributed data processing.


## Validation Update – 10 December 2026

The historical demonstration results above were calculated
using the initial, stricter shipment arrival classification rule.

The business logic was subsequently corrected to match the
project specification: a shipment is on time if it arrives
no more than 24 hours after its scheduled arrival.

The latest simulated validation produced:

- Unique shipments: 72
- On-time shipments: 68
- Delayed shipments: 4
- Overall reliability: 94.44%
- Reliability target: 55% on every lane
- All four shipping lanes: PASS
- Maximum reported publish-to-receipt latency: 7.2 seconds
- Python unit tests: 9 out of 9 passed

The earlier end-to-end freshness test was completed in
103 seconds using a manual dashboard refresh. Automatic
dashboard freshness remains unvalidated.

Historical event archiving and controlled replay have also
been successfully validated at demonstration scale.

Earlier results are retained as historical testing evidence.
The corrected reliability percentage does not represent an
improvement in real-world shipping performance.

See docs/alpine-reliability-validation.md for details.

## Budget update — 13 December 2026

The original decision was made against the historical $20 budget.
The revised launch cap is $40 per month.

The current gross list-price forecast is $19.35, or $21.28
including the 10% planning reserve. No free quotas or trial
credits are deducted.

The original accepted decision and historical evidence are
retained. See [current cost estimate](../cost-estimate.md).
