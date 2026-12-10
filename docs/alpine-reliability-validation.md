# Alpine Outdoor – Reliability Validation

## Customer Requirements

- Customer: Alpine Outdoor (SHP01)
- Transport mode: Ocean
- Reliability target: 55% on every shipping lane
- Freshness target: 15 minutes
- Monthly budget: $20

## Business Rule Correction

The initial implementation classified a shipment as on time only
when its actual arrival was earlier than or equal to its planned
arrival.

However, the project specification defines a shipment as on time
if it arrives no more than 24 hours after its scheduled arrival.

The implementation was corrected to follow this business rule.

## Implementation Changes

The following components were updated:

- transform.py: Corrected the shipment classification logic.
- demo.sh: Generated test shipments with different arrival delays.
- test_app.py: Added boundary and validation tests.
- business-dashboard.sql: Recalculated reliability using the
  corrected rule while retaining shipment deduplication.
- results.sh: Updated the reliability calculation.

The existing historical records were preserved without deleting
the BigQuery table or modifying the original arrival timestamps.

## Unit Testing

All nine Python unit tests passed.

The tests included:

- Early arrival
- Exact scheduled arrival
- Arrival within 24 hours
- Arrival exactly 24 hours late
- Arrival more than 24 hours late
- Missing required fields
- Missing timezone
- Incorrect customer
- Incorrect transport mode

## Deployment Validation

The updated Cloud Run application was successfully deployed.

- Service: alpine-processor
- Region: europe-west3
- Active revision: alpine-processor-00002-qrn
- Traffic allocation: 100%

## Live Streaming Validation

Twelve additional simulated shipment events were published through
the existing Pub/Sub streaming pipeline.

| Arrival delay | Classification | Shipments |
|---|---|---:|
| 1 hour early | On time | 4 |
| 12 hours late | On time | 4 |
| 30 hours late | Delayed | 4 |

The stored BigQuery classification results confirmed that the
updated Cloud Run application correctly applied the 24-hour rule.

## Final Reliability Results

| Shipping lane | Shipments | On time | Delayed | Reliability | Status |
|---|---:|---:|---:|---:|---|
| CNNGB-DEHAM | 18 | 17 | 1 | 94.44% | PASS |
| GBFXT-CNSHA | 18 | 17 | 1 | 94.44% | PASS |
| KRPUS-USLGB | 18 | 17 | 1 | 94.44% | PASS |
| NLRTM-USHOU | 18 | 17 | 1 | 94.44% | PASS |
| Total | 72 | 68 | 4 | 94.44% | PASS |

All four shipping lanes exceeded the customer reliability
target of 55% in the simulated demonstration.

## Dashboard Validation

Google Data Studio was manually refreshed and successfully
displayed:

- Total unique shipments: 72
- On-time shipments: 68
- Delayed shipments: 4
- Overall reliability: 94.44%

The maximum reported publish-to-receipt latency was 7.2 seconds.

No late processing records were reported by the validation query.

## Findings and Limitations

The initial 66.67% reliability result was based on a stricter
arrival classification rule.

Recalculating the previous 60 unique shipments using the correct
24-hour rule classified all 60 as on time.

The subsequent test introduced four genuinely delayed simulated
shipments, resulting in an overall reliability of 94.44%.

This change demonstrates correct implementation of the customer
business requirements rather than an improvement in actual
shipping performance.

All results are based on simulated shipment events and do not
establish production-scale reliability or availability.

Dashboard validation required a manual refresh. Automatic
end-to-end dashboard freshness remains unvalidated.

Earlier archive and replay tests remain valid as technical
evidence, but their historical reliability percentages used
the previous classification rule.
