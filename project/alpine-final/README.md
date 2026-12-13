# Alpine Outdoor – Cloud Freight Analytics Platform

## Project Overview

This project implements a cost-focused, event-driven
freight analytics platform for Alpine Outdoor (SHP01).

The platform processes simulated ocean shipment events,
calculates shipping lane reliability and presents
analytical results through a business dashboard.

## Customer Requirements

| Requirement | Target |
|---|---|
| Customer | Alpine Outdoor (SHP01) |
| Transport mode | Ocean |
| Data freshness | 15 minutes |
| Shipment reliability | 55% on every lane |
| Monthly cloud budget | $40 |

## Architecture

The platform follows a Kappa-style streaming architecture
using managed Google Cloud services.

- Google Pub/Sub: Shipment event ingestion.
- Cloud Run: Python-based event processing.
- Custom VPC: Network configuration.
- BigQuery: Analytical storage and SQL processing.
- Cloud Storage: Raw event archiving.
- Google Data Studio: Business dashboard.
- Cloud Monitoring: Operational monitoring.
- Cloud Billing: Budget monitoring.

Historical events can be retrieved from Cloud Storage
and republished through the existing Pub/Sub topic.

SQL-based deduplication prevents replayed shipment
events from inflating business metrics.

See the [Architecture Diagram](../../architecture/alpine-original.md).

## Deployment Configuration

- Google Cloud project: mano-515116
- Region: europe-west3
- Pub/Sub topic: alpine-ocean
- Push subscription: alpine-ocean-push
- Archive subscription: alpine-ocean-archive
- Cloud Run service: alpine-processor
- Cloud Run CPU: 1 vCPU
- Cloud Run memory: 256 MiB
- Minimum instances: 0
- Maximum instances per revision: 2
- Container concurrency: 4
- VPC: alpine-vpc
- Subnet: alpine-subnet
- Subnet CIDR: 10.72.0.0/26
- BigQuery dataset: alpine_final
- BigQuery table: arrivals
- BigQuery view: business_dashboard
- BigQuery partition retention: 30 days
- Cloud Storage bucket: mano-515116-raw
- Archive prefix: alpine-final/raw/

## Source Code

| File | Purpose |
|---|---|
| app.py | Receives and processes Pub/Sub events |
| transform.py | Validates and transforms shipment data |
| test_app.py | Automated Python unit tests |
| demo.sh | Generates simulated shipment events |
| deploy.sh | Deploys the core streaming infrastructure |
| results.sh | Validates shipment metrics |
| schema.json | Defines the BigQuery table schema |
| requirements.txt | Python dependencies |
| Procfile | Cloud Run application startup |
| business-dashboard.sql | Business analytics and deduplication |
| monitoring-dashboard.json | Monitoring dashboard configuration |

## Unit Testing

Run:

    python3 -m unittest -v test_app.py

Nine unit tests were successfully completed.

The tests cover shipment arrival classification,
the 24-hour boundary, customer filtering,
transport mode and input validation.

## Demonstration

The original platform is already deployed in
Google Cloud project mano-515116.

To publish twelve additional simulated shipment events:

    bash demo.sh mano-515116

To validate the results:

    bash results.sh mano-515116

Refresh the Google Data Studio dashboard manually
to display the latest available analytical results.

Each execution of demo.sh creates new simulated
shipment IDs and changes the cumulative results.

The results script evaluates the preceding 24 hours.
The dashboard uses the records available through
the BigQuery analytical view.

## Latest Validated Results

Validation date: 10 December 2026.

| Metric | Observed result |
|---|---:|
| Unique simulated shipments | 72 |
| On-time shipments | 68 |
| Delayed shipments | 4 |
| Overall shipment reliability | 94.44% |
| Reliability on every lane | 94.44% |
| Customer reliability target | 55% |
| Maximum reported publish-to-receipt latency | 7.2 seconds |
| Earlier dashboard freshness test | 103 seconds |
| Customer freshness target | 15 minutes |
| Python unit tests passed | 9/9 |
| Historical events successfully replayed | 12 |

## Shipment Reliability Rule

A shipment is classified as on time when its actual
arrival occurs no more than 24 hours after its
scheduled arrival.

The original stricter classification rule was
corrected in Python and BigQuery.

Existing historical arrival timestamps were preserved.

## Why This Architecture?

Managed services were selected to reduce infrastructure
management, operational complexity and cost.

Cloud Run supports scale-to-zero operation, avoiding
the need to maintain dedicated processing servers
during periods without incoming events.

A single streaming processing path reduces duplicated
business logic compared with a separate batch and
streaming implementation.

## Limitations

- Demonstration data is simulated.
- Results do not establish real-world shipping reliability.
- Automatic dashboard freshness remains unvalidated.
- The end-to-end freshness test used a manual refresh.
- Historical replay was validated at demonstration scale.
- SQL deduplication does not guarantee exactly-once
  physical event storage.
- Production-scale availability and recovery remain unvalidated.
- Gross no-free-tier launch estimate $19.35; with 10% reserve $21.28 against $40 ($18.72 headroom). Paid dashboard seat and uptime probes are production planning assumptions; not yet configured. Actual bills remain to be validated. See [cost model](../../docs/cost-estimate.md).
- The core deployment script does not yet provision every
  component of the completed platform.
- The current implementation focuses on Alpine Outdoor
  rather than a production multi-tenant platform.

## Supporting Documentation

- [Original Architecture](../../architecture/alpine-original.md)
- [Architecture Decision Records](../../docs/adr/)
- [Freshness Validation](../../docs/alpine-freshness-validation.md)
- [Reliability Validation](../../docs/alpine-reliability-validation.md)
- [Cost Estimation](../../docs/cost-estimate.md)

## Redesign proposal

25 shippers, 4× total events, 1-hour Alpine freshness. $271.97 gross; $299.17 with reserve ($11.97/shipper), within $375 total. The 26th shipper adds $10.61 including reserve. Proposed regional RPO <=1 hour, RTO <=2 hours and onboarding within one hour after approval. These targets are not yet validated. See [V2 proposal](../../docs/architecture/v2.md) and [board preview](../board-preview.md).
