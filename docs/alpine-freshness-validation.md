# Alpine Outdoor – End-to-End Data Freshness Validation

## Objective

Validate whether the implemented streaming architecture makes newly published shipment events visible on the business dashboard within the customer's 15-minute freshness requirement.

## Test Configuration

- Customer: Alpine Outdoor (SHP01)
- Test date: 2026-12-10
- Customer freshness target: 15 minutes
- Data Studio data freshness setting: 5 minutes
- Number of new simulated shipment events: 12
- Processing architecture: Kappa
- Pipeline: Pub/Sub, Cloud Run, BigQuery and Data Studio

## Recorded Timestamps

| Activity | Time (UTC) |
|---|---|
| Test started | 21:59:15 |
| Publishing completed | 21:59:26 |
| Dashboard validation | 22:00:58 |
| Total observed validation time | 103 seconds |

## Validation Results

| Metric | Before test | After test |
|---|---:|---:|
| Total unique shipments | 48 | 60 |
| On-time shipments | 32 | 40 |
| Delayed shipments | 16 | 20 |
| Overall shipment reliability | 66.67% | 66.67% |
| Shipments per lane | 12 | 15 |

All four shipping lanes achieved 66.67% reliability, exceeding the customer target of 55%.

The maximum reported publish-to-receipt latency across the shipping lanes was 7.2 seconds.

## Freshness Assessment

- Required freshness: 900 seconds
- Observed end-to-end validation time: 103 seconds
- Remaining time within the target: 797 seconds
- Validation result: PASS

The newly published shipment events were confirmed in BigQuery and the business dashboard within 1 minute and 43 seconds of starting the test.

## Limitations

The validation was conducted using simulated shipment events at demonstration scale.

The measured duration includes event publication, processing, storage, dashboard retrieval and manual validation.

The test confirms dashboard visibility within the freshness target under the tested conditions. It does not establish a guaranteed automatic refresh interval or production-scale service-level agreement.

The Data Studio data freshness setting was reduced
from 12 hours to 5 minutes.

The dashboard was manually refreshed using the
Refresh data option.

The observed end-to-end freshness was 103 seconds,
including event publishing, processing, storage,
manual dashboard refresh and validation.

Automatic dashboard refresh was not validated.

## Conclusion

The implemented streaming architecture successfully demonstrated end-to-end data freshness within the customer's 15-minute requirement.

All four shipping lanes also exceeded the 55% shipment reliability target in the simulated demonstration.

Production workload testing and monthly cost validation remain pending.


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
