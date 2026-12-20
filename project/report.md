# Project report

## 1. Architecture

Alpine Outdoor (SHP01) ships goods on four ocean-freight lanes. It needs shipment data updated within 15 minutes, at least 55% on-time arrivals on every lane, and a cloud budget of $40 per month.

For V1, I chose a Kappa-style design. Pub/Sub receives shipment events and sends them to Python on Cloud Run for processing. Cloud Storage keeps a raw copy so events can be replayed. BigQuery stores the processed data and calculates on-time performance for each lane. Data Studio displays the dashboard. Monitoring and Billing help track system health and cost. See the [V1 architecture](../architecture/alpine-original.md).

The shipment events are simulated, not live data from shipping companies.

## 2. Why these services?

Pub/Sub and Cloud Run reduce the need to manage servers. Cloud Run can scale down when it is not busy, which suits a small workload. BigQuery charges for queries rather than requiring reserved capacity. Cloud Storage keeps raw events for checking and replaying data.

The trade-off is that managed services can have cold starts, retries and usage-based costs. Pub/Sub can deliver an event more than once, so the dashboard counts unique shipment IDs to avoid counting the same shipment twice. The Terraform files are a reference; they do not prove that the full production system was deployed.

## 3. Tests and results

I corrected the on-time rule in Python and SQL: an arrival is on time if it is no more than 24 hours after its scheduled time. I archived and replayed 12 test events. Duplicate records did not increase the unique-shipment results. Nine unit tests passed.

The simulated data showed 68 of 72 unique shipments on time (94.44%). Each of the four lanes showed 17 of 18 on time (94.44%). This passes the 55% target for the simulated data only; it does not prove real-world shipping performance.

The maximum reported time from publishing an event to receiving it was 7.2 seconds. A manual dashboard refresh took 103 seconds. Automatic end-to-end freshness still needs to be verified. See the [reliability tests](../docs/alpine-reliability-validation.md), [freshness tests](../docs/alpine-freshness-validation.md) and [demo instructions](alpine-final/README.md).

## 4. V1 cost estimate

For 3,000 events and 15,000 queries per month in Frankfurt, the estimate is **$21.28 per month**, including a $1.93 reserve. This leaves $18.72 under the $40 budget. The estimate assumes paid dashboard access and includes estimated compute, storage, messaging, queries, logging, monitoring, build and networking costs. It uses no free trials or free allowances and is a forecast, not an actual bill. See the [cost breakdown](../docs/cost-estimate.md).

The system measures shipment reliability; it cannot guarantee that ships arrive on time.

## 5. V2 redesign proposal

The proposed redesign supports 25 shippers at four times V1's total volume. The target is hourly freshness and an average budget cap of $15 per shipper, or $375 per month.

V2 keeps Pub/Sub, Cloud Run and the Kappa-style flow, but adds separate tenant data areas and identity-based routing, data deletion within 30 days, a quota-controlled authenticated API, a Monday SFTP rail feed, and daily privacy-protected benchmark summaries. It also proposes CI/CD and remote Terraform state for five engineers, plus 15-minute backups to Belgium and recovery drills. The targets are 99.5% monthly availability, RPO of one hour or less, and a proposed RTO of two hours or less. These recovery and onboarding targets still need testing.

The estimated V2 cost is **$299.17 per month**, including a $27.20 reserve, or $11.97 per shipper. One month running V1 and V2 together is estimated at $320.45, before unexpected migration costs. The main risks are tenant data leakage and incomplete migration. The plan is to run both versions in parallel, compare unique shipment IDs, and switch back if results do not match.

V2 is a proposal, not a deployed system. Its cost, tenant isolation, freshness and recovery must be tested with real workloads before production. See the [V2 architecture](../docs/architecture/v2.md), [redesign priorities](../docs/redesign/impact.md) and [migration plan](../docs/redesign/migration-plan.md).
