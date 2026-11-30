# Workshop 6 – Air Events through Pub/Sub

**Project ID:** mano-515116
**Region:** europe-west3 (Frankfurt)
**Workshop date:** 30 November 2026

## 1. Webhook URL and Validation

Application URL:
https://mano-515116.ey.r.appspot.com

Webhook endpoint:
https://mano-515116.ey.r.appspot.com/events

The webhook accepts AIR events and publishes them to the
air-events Pub/Sub topic. The shipment ID is used as the
ordering key to maintain the order of events for each shipment.

OCEAN events are rejected because ocean freight events
are handled through Kafka.

The implemented Python validation is:

```python
if event["mode"] != "AIR":
    return jsonify(error="Only AIR events are accepted"), 400
```

### OCEAN Event Validation – Actual Test Result

The webhook was tested using an invalid OCEAN event.

Actual HTTP response:

```text
HTTP/2 400
content-type: application/json
```

Response body:

```json
{"error":"Only AIR events are accepted"}
```

Test Status: PASSED

The webhook successfully rejected the OCEAN event
with HTTP 400 Bad Request and a clear error message.

This confirms that the implemented validation works
as expected and prevents non-AIR events from being
published to the air-events Pub/Sub topic.


## 2. Air Event Ingestion – Step 5

The BigQuery subscription automatically writes the
published messages into freight.air_events_raw.

### SQL Query 1 – Event Distribution

```sql
SELECT
    JSON_VALUE(data, '$.event_type') AS event_type,
    COUNT(*) AS events
FROM `mano-515116.freight.air_events_raw`
GROUP BY event_type
ORDER BY events DESC;
```

### Results

| Event Type | Number of Events |
|------------|-----------------:|
| BOOKED     | 61               |
| RECEIVED   | 49               |
| DEPARTED   | 40               |
| ARRIVED    | 28               |
| DELIVERED  | 20               |
| DELAYED    | 3                |
| **Total**  | **201**          |

### Findings

A total of 201 records were successfully stored in BigQuery.
This is consistent with the 200 generated air events and
one valid manual test event.

BOOKED was the most frequent event type, with 61 records,
while DELAYED was the least frequent, with 3 records.

The results demonstrate that the integration between
App Engine, Pub/Sub and BigQuery is working successfully.

### SQL Query 2 – Event Publication Delay

```sql
SELECT
    JSON_VALUE(data, '$.shipment_id') AS shipment_id,
    JSON_VALUE(data, '$.event_type') AS event_type,
    TIMESTAMP_DIFF(
        publish_time,
        TIMESTAMP(JSON_VALUE(data, '$.event_time')),
        MILLISECOND
    ) AS delay_ms
FROM `mano-515116.freight.air_events_raw`
ORDER BY publish_time DESC
LIMIT 20;
```

### Results

| Metric                | Result  |
|-----------------------|--------:|
| Number of events      | 20      |
| Minimum delay         | 38 ms   |
| Maximum delay         | 121 ms  |
| Average delay         | 74.7 ms |

### Findings

The average publication delay was 74.7 milliseconds
for the 20 sampled events.

The results indicate that air events were published
to Pub/Sub quickly.

This query demonstrates the difference between event
time and Pub/Sub publication time. It does not measure
the additional time required to insert data into BigQuery.

## 3. Duplicate Events – Step 6

The event generator was configured to introduce
approximately 10% duplicate events.

```bash
python3 -m generator stream --mode air --sink http --http-url "$URL/events" --rate 5 --count 200 --duplicates 0.1
```

### SQL Query – Duplicate Detection

```sql
SELECT
    COUNT(*) AS messages,
    COUNT(DISTINCT message_id) AS pubsub_message_ids,
    COUNT(DISTINCT JSON_VALUE(data, '$.event_id'))
        AS distinct_events
FROM `mano-515116.freight.air_events_raw`
WHERE publish_time > TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(), INTERVAL 15 MINUTE
);
```

### Results

| Metric                       | Result |
|------------------------------|-------:|
| Total messages               | 400    |
| Distinct Pub/Sub message IDs | 400    |
| Distinct event IDs           | 381    |
| Duplicate records            | 19     |
| Duplicate percentage         | 4.75%  |

### Duplicate Calculation

Duplicate records = Total messages - Distinct event IDs

Duplicate records = 400 - 381 = 19

Duplicate percentage = (19 / 400) x 100 = 4.75%

### Findings

The query identified 400 messages with 400 unique
Pub/Sub message IDs but only 381 unique event IDs.

This means that 19 records were duplicate business
events with different Pub/Sub message IDs.

The observed duplicate percentage was 4.75% because
the query covered a 15-minute window that could include
events from both Step 4 and Step 6.

Pub/Sub uses at-least-once delivery, which means
messages may be delivered more than once.

Therefore, deduplication should be performed using
event_id rather than message_id to ensure idempotent
processing.

## 4. Replay with Seek – Step 7

The debug subscription was rewound by 10 minutes
using the Pub/Sub seek command.

```bash
gcloud pubsub subscriptions seek air-events-debug \
  --time=$(date -u -d '-10 minutes' +%Y-%m-%dT%H:%M:%SZ)
```

The messages were retrieved using:

```bash
gcloud pubsub subscriptions pull air-events-debug --limit=5 --auto-ack
```

### Results

- Seek operation completed successfully.
- Five AIR messages were retrieved.
- All five messages returned ACK_STATUS: SUCCESS.
- Shipment-based ordering keys were present.
- Message IDs and event information were available.

### Findings

The seek operation allows retained messages to
become available for processing again.

This functionality is similar to resetting consumer
offsets in Kafka.

Pub/Sub requires appropriate message retention settings
to replay acknowledged messages, whereas Kafka retains
messages in its log by default.

The seek and pull operations were successful. Confirming
that a specific previously acknowledged message was
replayed would require comparing its message ID with
the earlier pull results.

## 5. Recommendation – Pub/Sub vs Kafka

For our launch customer's air freight events, I would
recommend Pub/Sub because it is a fully managed service
that reduces infrastructure maintenance effort and can
be cost-effective for low or variable traffic.

Unlike our self-managed Kafka infrastructure, Pub/Sub
does not require us to maintain messaging servers.

Pub/Sub supports message ordering using shipment ID
as the ordering key and allows message replay using
the seek feature when retention is configured.

Therefore, I would continue using Pub/Sub for air freight
events and Kafka for ocean freight events, while monitoring
the operational costs as the data volume increases.
