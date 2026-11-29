
# Workshop 5: Kafka on GKE

## 1. Objective

The objective of this workshop was to deploy Apache Kafka on
Google Kubernetes Engine using the Strimzi operator and
understand event streaming, partitioning, consumer groups,
replication, fault tolerance and log replay.

## 2. Environment

- Google Cloud Project: mano-515116
- GKE Cluster: freight
- Zone: europe-west3-a
- Kubernetes Namespace: kafka
- Kafka Topic: ocean-events
- Kafka Brokers: 3
- Persistent Storage: 10 GB per broker
- Replication Factor: 3
- Configured Retention Period: 30 days
- Producer Image Version: v2

Producer image:
europe-west3-docker.pkg.dev/mano-515116/freight/generator:v2

The generator image was built and uploaded using Google Cloud
Build because the Docker push command encountered a connection
refused error in Cloud Shell.

## 3. Broker Failure Experiment

### Topic description while broker 1 was down

```text
PASTE YOUR ACTUAL STEP 7.2 OUTPUT HERE
```

### Observation

Kafka maintains three replicas of each partition. When
broker 1 is removed, the remaining synchronized brokers
can continue accepting messages under the configured
replication requirements.

## 4. Consumer Groups and Offset Reset

### Before resetting the offsets

```text
PASTE YOUR ACTUAL PRE-RESET OUTPUT HERE
```

### After resetting the offsets

```text
PASTE YOUR ACTUAL POST-RESET OUTPUT HERE
```

### Observation

Resetting the offsets to the earliest position allows the
consumer group to read previously consumed events again.
The consumer lag increases because previously processed
messages become available for reprocessing.

## 5. Shipment Partitioning

The events belonging to shipment LIVE-SHP01-000004
were stored in Partition 2. Kafka uses the shipment ID
as the message key, which sends events with the same key
to the same partition under the workshop configuration.

This maintains the order of events for an individual
shipment.

The observed shipment events were:

- BOOKED
- GATE_IN
- LOADED
- DEPARTED
- ARRIVED
- DISCHARGED

## 6. Fault Tolerance and Automatic Recovery

When broker 1 was deleted, Kafka could elect a new leader
for affected partitions. The producer could continue
publishing because the remaining two synchronized brokers
satisfied the minimum replication requirement.

The Strimzi operator automatically recreated the deleted
broker, allowing it to synchronize and rejoin the ISR.

## 7. Log Replay

The consumer group ops-dashboard was successfully reset
to the earliest offsets and to a position corresponding
to 10 minutes ago.

The following offsets were observed during the original
10-minute reset experiment:

| Partition | Current Offset | Log-End Offset | Lag |
|-----------|----------------|----------------|-----|
| 0         | 271            | 680            | 409 |
| 1         | 262            | 674            | 412 |
| 2         | 296            | 697            | 401 |

Ten historical events were successfully replayed,
confirming that Kafka retains events even after they
have been consumed.

## 8. Conclusion

This workshop demonstrated how Apache Kafka supports
real-time event streaming, partition-based ordering,
independent consumer groups, fault tolerance and
historical event replay.

Kafka can support resilient data pipelines in which
historical events can be reprocessed to rebuild
downstream application outputs.
