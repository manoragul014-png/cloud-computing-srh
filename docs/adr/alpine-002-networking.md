# ADR 002: Custom VPC over Default Networking

## Status

Accepted

Date: 2026-12-10

## Context

Launch customer: Alpine Outdoor (SHP01).

- Monthly budget: $20
- Data freshness target: 15 minutes
- Shipment reliability target: 55% on every shipping lane
- Business focus: Cost efficiency

The platform requires controlled network configuration
for its cloud-based shipment processing infrastructure.

## Options considered

1. **Default VPC:**
   Provides preconfigured networking and simplifies
   initial deployment, but offers less control over
   the initial network configuration.

2. **Google-managed networking without a custom VPC:**
   Cloud Run can communicate with Google Cloud services
   without a dedicated custom network.
   This reduces configuration and maintenance effort.

3. **Custom VPC:**
   Provides explicit control over subnet configuration,
   IP address ranges, routing and network policies.

## Decision

We selected a custom Google Cloud VPC as the networking
component for Alpine Outdoor.

The Cloud Run processor uses Direct VPC egress through
a dedicated subnet with Private Google Access enabled.

This provides greater control over outbound networking
and allows future network configuration changes.

A custom VPC is not mandatory for Cloud Run.
It was selected to demonstrate controlled network
architecture and support future expansion.

## Implementation

- VPC network: alpine-vpc
- Subnet: alpine-subnet
- Subnet mode: Custom
- Region: europe-west3
- IP range: 10.72.0.0/26
- Routing mode: Regional
- Private Google Access: Enabled
- Direct VPC egress: All traffic
- Connected Cloud Run service: alpine-processor

## Evidence

Cloud Shell verification confirmed that:

- The custom VPC exists.
- The subnet is correctly configured.
- Private Google Access is enabled.
- Cloud Run is connected to alpine-vpc and alpine-subnet.
- Direct VPC egress is configured for all traffic.

Pub/Sub delivers events to Cloud Run using authenticated
HTTPS requests. The VPC configuration controls outbound
traffic from Cloud Run.

## Consequences

- **Cost:** The design does not introduce dedicated
  networking servers. Potential network traffic charges
  must be included in the monthly cost estimate.

- **Freshness:** The network supports communication
  between the processor and Google Cloud APIs.
  It does not independently guarantee the freshness target.

- **Complexity:** Custom subnet and routing configuration
  require additional setup and monitoring.

- **What gets harder:** Network troubleshooting, IP address
  planning and future connectivity changes require
  additional configuration.

The custom VPC does not automatically make all managed
Google Cloud services private or guarantee complete
network isolation.

## Budget update — 13 December 2026

The original decision was made against the historical $20 budget.
The revised launch cap is $40 per month.

The current gross list-price forecast is $19.35, or $21.28
including the 10% planning reserve. No free quotas or trial
credits are deducted.

The original accepted decision and historical evidence are
retained. See [current cost estimate](../cost-estimate.md).
