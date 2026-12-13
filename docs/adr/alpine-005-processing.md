# ADR 005: Kappa-Inspired Architecture over Lambda Architecture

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

The platform requires continuous monitoring of ocean
shipment events and timely analytical reporting.

The current workload involves lightweight event
transformations and shipment reliability calculations.

Maintaining separate batch and streaming pipelines
would introduce additional infrastructure, development
and operational complexity.

## Options considered

1. **Batch processing (Sessions 3 and 8):**

   Processes accumulated data at scheduled intervals.
   Suitable for large historical datasets, but scheduled
   processing can introduce delays.

2. **Lambda architecture (Session 3):**

   Combines a batch layer, a speed layer and a serving
   layer.

   It supports historical analysis and low-latency
   processing but requires maintaining separate
   processing paths.

3. **Kappa architecture (Session 3):**

   Uses a single logical streaming processing path.
   Historical data can be reprocessed by replaying
   retained events through the processing pipeline.

   This reduces duplicated processing logic but
   requires reliable event retention and replay.

## Decision

We selected a Kappa-inspired streaming architecture
for Alpine Outdoor.

Shipment events are processed as they arrive rather
than waiting for a scheduled batch processing job.

Google Pub/Sub receives shipment events and delivers
them to Cloud Run.

Cloud Run validates and transforms the events before
writing processed records into BigQuery.

BigQuery provides analytical SQL views for the
business dashboard in Google Data Studio.

Lambda architecture was not selected because the
current workload does not justify maintaining
separate batch and streaming processing pipelines.

The design is described as Kappa-inspired because
historical event retention and replay have not yet
been fully implemented and validated.

## Implementation

- Data ingestion: Google Pub/Sub
- Compute: Google Cloud Run
- Networking: Custom VPC
- Analytical storage: Google BigQuery
- Visualization: Google Data Studio
- Processing approach: Event-driven streaming
- Separate batch processing pipeline: Not deployed

## Evidence

The deployed streaming pipeline demonstrated:

- 48 unique simulated shipment events processed.
- 32 on-time shipments.
- 16 delayed shipments.
- Overall shipment reliability of 66.67%.
- All four shipping lanes exceeded the 55% reliability target.
- Maximum observed publish-to-receipt latency of 7.2 seconds.
- Zero late processing events.
- Business dashboard successfully updated from 24 to 36 shipments during the initial streaming demonstration.

### Historical Event Replay Validation

A Cloud Storage export subscription was implemented to archive original shipment events.

The archive and replay test demonstrated:

- 12 new shipment events successfully archived in Cloud Storage.
- All 12 archived events contained unique event IDs and shipment IDs.
- The same 12 historical events were republished through Pub/Sub and processed using the existing Cloud Run pipeline.

| Metric | Before Replay | After Replay |
|---|---:|---:|
| Physical records | 48 | 60 |
| Unique events | 48 | 48 |
| Unique shipments | 48 | 48 |
| Duplicate event rows | 0 | 12 |
| Shipment reliability | 66.67% | 66.67% |

SQL-based deduplication using ROW_NUMBER() and shipment_id prevented duplicate shipments from affecting business results.

This demonstrates Kappa architecture principles by using the same processing pipeline for live events and historical replay without maintaining a separate batch processing pipeline.

Business-level idempotency was successfully demonstrated at the tested workload. Exactly-once physical storage, full historical recovery, large-scale replay and out-of-order event handling remain limitations requiring further validation.

Full end-to-end dashboard freshness and monthly production costs also require separate validation.
## Consequences

- **Cost:** Maintaining one primary processing
  path avoids the additional infrastructure and
  duplicated logic of separate batch and streaming
  pipelines.

  The total monthly production cost must still
  be validated against the $20 customer budget.

- **Freshness:** Events are processed as they arrive.
  This supports timely updates without waiting for
  scheduled batch processing.

- **Complexity:** A single processing path reduces
  duplicated business logic and simplifies
  maintenance and monitoring.

- **What gets harder:** Historical corrections,
  replaying large event volumes, handling duplicate
  events, preserving event history and processing
  out-of-order events require careful design.

Historical event retention and controlled replay have
been demonstrated successfully using Cloud Storage
and the existing streaming pipeline.

Business-level deduplication was validated with 12
replayed events. Production-scale replay, historical
corrections and out-of-order event handling require
further validation.

Lambda architecture or distributed processing
may be reconsidered if future requirements
justify separate historical processing pipelines.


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
