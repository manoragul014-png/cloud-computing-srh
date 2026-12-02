# Session 7 – Speed Layer on Dataflow

## Pipeline Architecture

The Apache Beam pipeline processes ocean events from Kafka and air events from Google Pub/Sub using Google Cloud Dataflow.

1. Read ocean events from Kafka and air events from Pub/Sub.
2. Combine both event streams into a single pipeline.
3. Archive the original incoming messages in Cloud Storage, including invalid and duplicate messages.
4. Parse and validate JSON messages, returning None for unusable events.
5. Assign timestamps based on when events actually occurred.
6. Remove duplicate events using their event IDs.
7. Write valid, unique events into the BigQuery live_events table.
8. Aggregate departures per port using five-minute event-time windows.
9. Use the live_status view to display the latest event for each shipment.

## Launch Customer and Freshness Target

Launch customer: Alpine Outdoor (SHP01).

- Required data freshness: 15 minutes (900 seconds).
- Measured seconds_behind: 51 seconds.
- Observed Dataflow watermark age: 12 seconds.
- Dataflow workers: 1.

The measured freshness of 51 seconds was within the customer's 15-minute target at the time of the query. Data freshness is conceptually more closely related to seconds_behind than system latency because both relate to event time, although they measure different aspects of freshness.

## SQL Query Findings

The live_status query identified three delayed shipments: one air shipment and two ocean shipments. The reported delays were 57, 69 and 22 hours. This demonstrates that both transportation modes are represented in BigQuery.

The departures_by_port query initially returned no rows because the event-time windows had not yet produced results.

## Recommended Improvement

For Alpine Outdoor, I would add a data freshness monitoring alert that notifies the operations team when freshness exceeds 15 minutes. This would help identify streaming delays early and support the customer's freshness requirement.

## Conclusion

The Dataflow streaming pipeline integrates ocean and air events and provides near-real-time shipment monitoring through BigQuery. The raw archive is designed to preserve original messages for future batch processing and recovery.
