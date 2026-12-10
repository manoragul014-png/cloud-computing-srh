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

The deployed BigQuery solution produced the
following simulated demonstration results:

- Total shipments: 36
- On-time shipments: 24
- Delayed shipments: 12
- Overall shipment reliability: 66.67%
- Reliability target: 55%
- Shipping lanes evaluated: 4
- Reliability result on every lane: PASS

The business dashboard successfully updated
from 24 to 36 shipments after additional events
were published.

These results demonstrate successful storage,
SQL aggregation and dashboard integration
at the tested workload.

The simulated reliability results do not prove
that real-world shipping performance has improved.

## Consequences

- **Cost:** BigQuery supports usage-based storage
  and query processing without maintaining dedicated
  database servers. Frequent queries, streaming
  ingestion and increasing storage volumes may
  introduce additional costs.

  The monthly production cost must be validated
  against the $20 customer budget.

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

Raw event archiving, historical replay and
production-scale cost validation remain pending.

Databricks may be reconsidered if future requirements
introduce advanced lakehouse analytics, machine
learning or complex distributed data processing.
