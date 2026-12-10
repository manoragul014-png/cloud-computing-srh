# Alpine Outdoor – Deployment and Historical Replay Guide

## 1. Prerequisites

- Google Cloud project with billing enabled.
- Google Cloud Shell or Google Cloud CLI.
- BigQuery CLI.
- Python 3.
- Appropriate deployment and IAM permissions.

The demonstrated platform is already deployed in:

- Project: mano-515116
- Region: europe-west3

The following instructions document how to reproduce
the platform. They do not need to be executed again
against the existing working deployment.

## 2. Deploy the Core Streaming Infrastructure

From the application directory, execute:

    bash deploy.sh mano-515116

The deployment script configures:

- Required Google Cloud APIs
- Service accounts and IAM permissions
- Custom VPC and subnet
- Private Google Access
- Cloud Run application
- BigQuery dataset and partitioned table
- Pub/Sub topic
- Authenticated push subscription

Cloud Run is configured to scale to zero during idle
periods.

## 3. Create the Business Analytics View

Execute:

    bq --project_id=mano-515116 \
      --location=europe-west3 query \
      --use_legacy_sql=false \
      < business-dashboard.sql

The SQL view provides shipment deduplication,
reliability calculations and processing metrics.

Shipment reliability uses the corrected 24-hour
arrival classification rule.

## 4. Configure Raw Event Archiving

The demonstrated implementation uses the existing
Cloud Storage bucket mano-515116-raw.

The bucket is located in europe-west3 and uses
Standard storage with public access prevention
and uniform bucket-level access.

For a new deployment, create the bucket if it does
not already exist:

    gcloud storage buckets create gs://mano-515116-raw \
      --project=mano-515116 \
      --location=europe-west3 \
      --default-storage-class=STANDARD \
      --uniform-bucket-level-access \
      --public-access-prevention

Obtain the project number:

    PROJECT_NUMBER=$(gcloud projects describe mano-515116 \
      --format='value(projectNumber)')

Grant bucket-level permissions to the Pub/Sub
service agent:

    gcloud storage buckets add-iam-policy-binding \
      gs://mano-515116-raw \
      --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-pubsub.iam.gserviceaccount.com" \
      --role="roles/storage.objectCreator"

    gcloud storage buckets add-iam-policy-binding \
      gs://mano-515116-raw \
      --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-pubsub.iam.gserviceaccount.com" \
      --role="roles/storage.legacyBucketReader"

Create the archive subscription if it does not
already exist:

    gcloud pubsub subscriptions create alpine-ocean-archive \
      --project=mano-515116 \
      --topic=alpine-ocean \
      --cloud-storage-bucket=mano-515116-raw \
      --cloud-storage-file-prefix=alpine-final/raw/ \
      --cloud-storage-file-suffix=.jsonl \
      --cloud-storage-output-format=text \
      --cloud-storage-max-duration=1m

This subscription archives raw shipment events
independently of the Cloud Run push subscription.

## 5. Verify the Archive Subscription

    gcloud pubsub subscriptions describe alpine-ocean-archive \
      --project=mano-515116

List archived event files:

    gcloud storage ls \
      "gs://mano-515116-raw/alpine-final/raw/*.jsonl"

Archive files may take time to appear.

## 6. Controlled Historical Replay

Select a specific set of archived event files.

Download the selected files into a local JSONL
replay file using gcloud storage cat.

Do not retrieve and replay the entire archive
without reviewing its contents.

Validate that the selected events contain the
required fields and unique event IDs.

For the original replay demonstration, a local
snapshot containing 12 unique events was selected.

The events were republished through the original
Pub/Sub topic using their existing event IDs.

Example replay procedure:

    python3 - <<'PY'
    import json
    import subprocess

    with open("replay-events.jsonl") as f:
        events = [
            json.loads(line)
            for line in f
            if line.strip()
        ]

    assert len(events) == 12
    assert len({e["event_id"] for e in events}) == 12

    for event in events:
        subprocess.run([
            "gcloud", "pubsub", "topics", "publish",
            "alpine-ocean",
            "--project=mano-515116",
            "--message=" + json.dumps(event)
        ], check=True)

    print("Successfully replayed", len(events), "events")
    PY

This example is restricted to the original
12-event test snapshot.

Replaying events can create additional physical
BigQuery rows and additional archive files.

SQL-based deduplication protects business
shipment counts from duplicate replayed records.

Exactly-once physical storage is not guaranteed.

## 7. Configure Cloud Monitoring

For a new deployment, inspect the supplied
monitoring-dashboard.json configuration and
adjust project-specific identifiers if necessary.

Create the monitoring dashboard:

    gcloud monitoring dashboards create \
      --project=mano-515116 \
      --config-from-file=monitoring-dashboard.json

The existing monitoring dashboard does not need
to be recreated.

## 8. Configure the Business Dashboard

In Google Data Studio:

1. Create a BigQuery data source.
2. Select project mano-515116.
3. Select dataset alpine_final.
4. Select view business_dashboard.
5. Configure data freshness to 5 minutes.
6. Create shipment and reliability scorecards.
7. Create shipping lane comparison charts.
8. Create a processing latency comparison chart.
9. Create a detailed shipping lane performance table.

The demonstrated dashboard requires a manual
data refresh to confirm new analytical results.

Automatic dashboard freshness has not been validated.

## 9. Configure Budget Monitoring

In Google Cloud Billing, configure a monthly
budget corresponding to the customer requirement.

The customer budget is 20 USD per month.

The demonstration billing budget was configured
as 20 EUR in the existing billing account.

These currencies must be distinguished in the
production cost estimate.

Budget notifications provide spending alerts
and do not automatically stop cloud expenditure.

## 10. Run Validation

Run Python unit tests:

    python3 -m unittest -v test_app.py

Check shipment metrics:

    bash results.sh mano-515116

For a new demonstration, publish test events:

    bash demo.sh mano-515116

Allow time for event delivery and query processing,
then run the results script again.

Refresh the business dashboard to inspect the results.

Each demonstration run creates new shipment IDs.

## 11. Validation Evidence

The final simulated reliability validation recorded:

- 72 unique shipments
- 68 on-time shipments
- 4 delayed shipments
- 94.44% reliability on every lane
- 55% customer reliability target
- 9 successful Python unit tests

The earlier historical replay test recorded:

- 12 archived events replayed
- 60 physical BigQuery records after replay
- 48 unique shipment events
- 12 duplicate event rows
- 48 shipments in the deduplicated analytics

These figures represent different test checkpoints.

## 12. Known Limitations

The current deployment is a single-customer prototype.

Historical events are archived only after the archive
subscription has been created.

Production-scale recovery, automated replay,
regional disaster recovery and automatic dashboard
freshness remain unvalidated.

The deployment script and manual configuration steps
document the implemented platform. Full Terraform
automation and a clean-environment reproduction test
remain outstanding.

## References

https://cloud.google.com/pubsub/docs/create-cloudstorage-subscription

https://cloud.google.com/sdk/gcloud/reference/monitoring/dashboards/create

See also the project architecture and validation
documentation in this repository.
