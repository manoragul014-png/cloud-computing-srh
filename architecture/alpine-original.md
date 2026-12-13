# Alpine Outdoor (SHP01) – Original Architecture

## Customer Requirements

- Customer: Alpine Outdoor (SHP01)
- Scope: Ocean freight monitoring
- Monthly budget: $40
- Data freshness target: 15 minutes
- Shipment reliability target: 55% on every shipping lane
- Business priority: Cost efficiency

## Architecture Decision

Kappa architecture using a single event-driven processing pipeline, managed Google Cloud services, historical event archiving and controlled replay.

## Architecture Diagram

```mermaid
flowchart TD
    A["Simulated Shipment Events"] --> B["Google Pub/Sub: alpine-ocean"]

    B -->|Authenticated push| C["Cloud Run: alpine-processor"]
    B -->|Archive subscription| D["Cloud Storage: Raw JSONL Events"]

    D -.->|Controlled historical replay| B

    subgraph VPC["Custom VPC: alpine-vpc"]
        E["alpine-subnet: 10.72.0.0/26"]
    end

    C -->|Direct VPC egress| E
    E -->|Private Google Access| F["BigQuery: arrivals"]
    F --> G["BigQuery SQL View: business_dashboard"]
    G --> H["Google Data Studio"]
    H --> J["Alpine Outdoor Business Users"]

    B -.-> M["Cloud Monitoring"]
    C -.-> M

    N["Google Cloud Billing"] -.-> O["Monthly Budget Monitoring"]
```

## Technology Selection

| Architecture layer | Selected technology |
|---|---|
| Ingestion | Google Pub/Sub |
| Network | Custom Google Cloud VPC |
| Compute | Google Cloud Run |
| Raw event storage | Google Cloud Storage |
| Analytical storage | Google BigQuery |
| Processing | Event-driven streaming using Python |
| Processing pattern | Kappa architecture |
| Visualization | Google Data Studio |
| Monitoring | Google Cloud Monitoring |
| Cost management | Google Cloud Billing |

## Implementation Details

- Project: mano-515116
- Cloud Run region: europe-west3
- Pub/Sub topic: alpine-ocean
- Push subscription: alpine-ocean-push
- Archive subscription: alpine-ocean-archive
- Cloud Run service: alpine-processor
- Maximum Cloud Run instances: 2
- VPC: alpine-vpc
- Subnet: alpine-subnet
- CIDR: 10.72.0.0/26
- Private Google Access: Enabled
- Direct VPC egress: All traffic
- Cloud Storage bucket: mano-515116-raw
- Archive prefix: alpine-final/raw/
- Archive format: JSONL
- Archive maximum batching duration: 60 seconds
- BigQuery dataset: alpine_final
- BigQuery table: arrivals
- BigQuery view: business_dashboard

## Data Processing Flow

1. Simulated shipment events are published to Google Pub/Sub.
2. An authenticated push subscription delivers events to Cloud Run.
3. Cloud Run validates and transforms incoming events using Python.
4. Processed shipment records are inserted into BigQuery.
5. A separate Pub/Sub subscription archives raw shipment events in Cloud Storage.
6. BigQuery SQL removes duplicate shipment records from the business metrics and calculates shipment reliability.
7. Google Data Studio visualizes the analytical results.
8. Archived events can be retrieved and republished through the same Pub/Sub topic for controlled historical replay.

## Demonstration Results

| Metric | Observed result |
|---|---:|
| Total unique simulated shipments | 48 |
| On-time shipments | 32 |
| Delayed shipments | 16 |
| Overall shipment reliability | 66.67% |
| Reliability on all four lanes | 66.67% |
| Customer reliability target | 55% |
| Maximum reported publish-to-receipt latency | 7.2 seconds |
| Customer freshness target | 15 minutes |

All four shipping lanes exceeded the customer reliability target in the simulated demonstration.

The measured publish-to-receipt latency was below the freshness target. However, full end-to-end dashboard freshness remains to be validated separately.

The business dashboard successfully updated from 24 to 36 shipments during the original demonstration. Subsequent archiving and replay testing increased the verified analytical shipment count to 48.

## Historical Archiving and Replay Validation

| Metric | Observed result |
|---|---:|
| Original events archived | 12 |
| Initial archive files created | 8 |
| Unique archived event IDs | 12 |
| Events successfully replayed | 12 |
| BigQuery physical rows after replay | 60 |
| Unique shipment events | 48 |
| Duplicate event rows | 12 |
| Business shipment count after replay | 48 |
| Overall reliability after replay | 66.67% |

SQL-based deduplication successfully prevented replayed shipment events from inflating business metrics.

Historical events were successfully retrieved from Cloud Storage and republished through the existing streaming pipeline without deploying a separate batch processing pipeline.

The test validates controlled replay at the demonstrated workload. It does not establish exactly-once physical storage or complete disaster recovery. Events published before the archive subscription was created were not captured by that subscription.

## Design Approach

The architecture uses a single event-driven processing path instead of maintaining separate batch and streaming pipelines.

Managed cloud services were selected to reduce infrastructure management, operational complexity and cost.

Raw event archiving and controlled historical replay have been implemented and successfully validated at demonstration scale.

The gross monthly production cloud-cost forecast (no credits or free quotas) is $19.35; including 10% reserve it is $21.28, against $40. See [list-price cost model](../docs/cost-estimate.md). The forecast includes a paid Data Studio Pro seat and uptime checks; the current demo uses standard edition and does not establish these production controls.

Actual production costs, production-scale retention,
automated recovery and automatic end-to-end dashboard
freshness remain to be validated.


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
