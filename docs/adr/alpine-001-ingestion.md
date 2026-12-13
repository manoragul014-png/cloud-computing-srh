# ADR 001: Google Pub/Sub over Apache Kafka

## Status
Accepted

Date: 2026-12-10

## Context

Launch customer: Alpine Outdoor (SHP01).

- Business focus: Cost efficiency
- Monthly budget: $20
- Data freshness target: 15 minutes
- Shipment reliability target: 55% on every shipping lane
- Scope: Ocean freight monitoring

The platform requires continuous ingestion of shipment
events without maintaining expensive dedicated infrastructure.

## Options considered

1. **Apache Kafka on GKE (Session 5):**
   A distributed event-streaming platform that provides
   greater control over partitions, retention and brokers.
   However, it introduces cluster costs, infrastructure
   management and operational complexity.

2. **Google Pub/Sub (Session 6):**
   A fully managed messaging service that supports
   asynchronous event ingestion, automatic scaling
   and integration with Google Cloud services.

## Decision

We selected Google Pub/Sub as the single data ingestion
technology for Alpine Outdoor.

Pub/Sub delivers shipment events through an authenticated
push subscription to the Cloud Run processor.

We rejected Kafka on GKE because maintaining a dedicated
cluster is unnecessary for the expected small workload
and introduces additional cost and management effort.

## Implementation

- Topic: alpine-ocean
- Subscription: alpine-ocean-push
- Consumer: alpine-processor (Cloud Run)
- Delivery: Authenticated push subscription

## Evidence

- 36 simulated shipment events processed successfully.
- Maximum observed publish-to-receipt latency: 7.2 seconds.
- No unread messages at the observed monitoring checkpoint.
- Business dashboard updated successfully after publishing
  additional shipment events.

These results demonstrate feasibility at small scale.
Production load and full dashboard freshness still
require separate validation.

## Consequences

- **Cost:** Usage-based messaging avoids the need for
  dedicated Kafka brokers and GKE worker nodes.
  Exact monthly cost will be validated in the production
  cost estimate against the $20 budget.

- **Freshness:** Event-driven ingestion supports the
  15-minute freshness requirement.

- **Complexity:** Google manages the messaging
  infrastructure, reducing operational overhead.

- **What gets harder:** Increased dependence on Google
  Cloud, reduced broker-level control and the need to
  handle duplicate deliveries and retention limitations.

Historical event archiving and replay require
separate implementation and validation.

## Budget update — 13 December 2026

The original decision was made against the historical $20 budget.
The revised launch cap is $40 per month.

The current gross list-price forecast is $19.35, or $21.28
including the 10% planning reserve. No free quotas or trial
credits are deducted.

The original accepted decision and historical evidence are
retained. See [current cost estimate](../cost-estimate.md).
