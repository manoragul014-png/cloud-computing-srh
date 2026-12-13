# ADR 003: Cloud Run as the Compute Component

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

The platform requires a compute component to receive
shipment events, validate incoming data, calculate
shipment reliability and write records into BigQuery.

The expected workload involves lightweight event
transformations rather than complex distributed
data processing.

## Options considered

1. **Compute Engine (Session 1):**
   Provides virtual machines with greater control over
   the operating system, but requires infrastructure
   management and potentially continuous running costs.

2. **Google Kubernetes Engine (Sessions 4 and 5):**
   Provides container orchestration and infrastructure
   control, but introduces cluster management and
   additional operational complexity.

3. **App Engine (Session 6):**
   Provides managed application hosting and automatic
   scaling. It is a viable alternative for this workload,
   but Cloud Run offers greater container flexibility.

4. **Dataflow (Session 7):**
   Provides managed batch and streaming data processing.
   It is suitable for complex pipelines, windowing and
   large-scale transformations. These capabilities are
   not currently required by Alpine Outdoor.

5. **Dataproc (Session 8):**
   Provides managed Spark and Hadoop processing.
   Distributed computing is unnecessary for the
   current lightweight event transformations.

6. **Databricks (Session 9):**
   Provides distributed data engineering, analytics
   and lakehouse capabilities. It introduces unnecessary
   platform complexity for the current workload.

7. **Cloud Run (discussed in Session 6):**
   Provides serverless container execution, automatic
   scaling and event-driven application processing
   without managing dedicated servers.

## Decision

We selected Google Cloud Run as the single primary
compute component for Alpine Outdoor.

The Python application is deployed as a containerized
Cloud Run service that receives authenticated Pub/Sub
push requests.

The application validates shipment events, filters
the relevant customer and transport mode, determines
shipment punctuality and writes processed records
into BigQuery.

Cloud Run was selected because its event-driven
execution model is appropriate for the expected
small and intermittent workload.

We rejected dedicated clusters and distributed
processing engines because their additional
capabilities are not currently required.

## Implementation

- Cloud Run service: alpine-processor
- Region: europe-west3
- Application language: Python
- Maximum instances: 2
- Event source: Google Pub/Sub
- Destination: BigQuery
- Network: alpine-vpc
- Subnet: alpine-subnet
- Direct VPC egress: All traffic
- Authentication: Pub/Sub push service account

## Evidence

- All five application unit tests passed.
- 36 simulated shipment events processed successfully.
- Maximum observed publish-to-receipt latency:
  7.2 seconds.
- No unread shipment events at the observed
  monitoring checkpoint.
- Cloud Monitoring displayed Cloud Run request
  activity and request latency.
- Business dashboard updated successfully from
  24 to 36 shipments.

These observations demonstrate successful operation
at the tested workload.

They do not establish production-scale performance
or guarantee full end-to-end dashboard freshness.

## Consequences

- **Cost:** Cloud Run supports usage-based execution
  and can scale to zero when configured accordingly.
  This avoids maintaining dedicated compute clusters.
  The actual monthly cost must be validated against
  the $20 customer budget.

- **Freshness:** Event-driven processing allows
  shipment events to be handled as they arrive.
  Cold starts, retries and dashboard caching may
  affect overall freshness.

- **Complexity:** Google manages the underlying
  servers and container execution infrastructure,
  reducing operational management.

- **What gets harder:** Complex stateful stream
  processing, large-scale distributed transformations
  and advanced event-time windowing would require
  additional application logic or a different
  processing platform.

The application must also handle duplicate events,
failed requests and retries correctly.

Dataflow may be reconsidered if future customer
requirements introduce sufficiently complex or
high-volume streaming workloads.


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
