
# Alpine Outdoor – Original Architecture (V1)

## Customer Requirements

- Customer: Alpine Outdoor (SHP01)
- Business priority: Cost optimisation
- Transportation mode: Ocean freight
- Freshness target: 15 minutes
- Reliability target: 55% on every shipping lane
- Monthly budget: $20

## Architecture Diagram

```mermaid
flowchart TD
    A["Shipment Event Generator"]

    subgraph GCP["Google Cloud Platform"]
        B["Pub/Sub - Data Ingestion"]
        C["Cloud Run - Event Processing"]

        subgraph VPC["Custom VPC - alpine-vpc"]
            N["alpine-subnet - 10.72.0.0/26"]
        end

        D["BigQuery - Storage and Analytics"]
        E["BigQuery Business Dashboard View"]
        F["Cloud Monitoring"]
        G["Cloud Billing Budget"]

        B -->|Authenticated Push| C
        C -->|Direct VPC Egress| N
        N -->|Google API Access| D
        D --> E
        B -.-> F
        C -.-> F
    end

    A --> B
    E --> H["Data Studio - Business Dashboard"]
    H --> I["Alpine Outdoor"]
    F --> J["Platform Administrator"]
    G --> J
```

## Selected Technologies

| Component | Technology |
|---|---|
| Data ingestion | Google Cloud Pub/Sub |
| Network | Custom Google Cloud VPC |
| Compute | Google Cloud Run |
| Storage | Google BigQuery |
| Processing | Event-driven streaming |
| Visualization | Google Data Studio |
| Monitoring | Google Cloud Monitoring |
| Cost management | Google Cloud Billing |

## Implementation Details

- Project: mano-515116
- Cloud Run region: europe-west3
- Pub/Sub topic: alpine-ocean
- Subscription: alpine-ocean-push
- Cloud Run service: alpine-processor
- Maximum Cloud Run instances: 2
- VPC: alpine-vpc
- Subnet: alpine-subnet
- CIDR: 10.72.0.0/26
- Private Google Access: Enabled
- Direct VPC egress: All traffic
- BigQuery dataset: alpine_final
- BigQuery table: arrivals
- BigQuery view: business_dashboard

## Demonstration Results

| Metric | Observed result |
|---|---|
| Total simulated shipments | 36 |
| On-time shipments | 24 |
| Delayed shipments | 12 |
| Overall reliability | 66.67% |
| Reliability on all four lanes | 66.67% |
| Customer reliability target | 55% |
| Maximum observed processing latency | 7.2 seconds |
| Customer freshness target | 15 minutes |

All four shipping lanes exceeded the reliability target
in the simulated demonstration.

The measured processing latency was below the freshness
target. Full end-to-end dashboard freshness remains to
be validated separately.

The business dashboard successfully updated from 24
to 36 shipments after publishing 12 additional events.

## Design Approach

The architecture uses a single event-driven processing path
instead of maintaining separate batch and streaming pipelines.

Managed cloud services were selected to reduce infrastructure
management and operational overhead.

Production cost estimation and historical event replay
validation remain pending.
