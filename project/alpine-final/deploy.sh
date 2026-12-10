#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PROJECT="${1:?Usage: bash deploy.sh PROJECT_ID}"
REGION=europe-west3
gcloud services enable run.googleapis.com pubsub.googleapis.com bigquery.googleapis.com compute.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com --project="$PROJECT"
NUMBER=$(gcloud projects describe "$PROJECT" --format='value(projectNumber)')
for NAME in alpine-worker alpine-push; do
  gcloud iam service-accounts describe "$NAME@$PROJECT.iam.gserviceaccount.com" --project="$PROJECT" >/dev/null 2>&1 || gcloud iam service-accounts create "$NAME" --project="$PROJECT"
done
gcloud compute networks describe alpine-vpc --project="$PROJECT" >/dev/null 2>&1 || gcloud compute networks create alpine-vpc --subnet-mode=custom --project="$PROJECT"
gcloud compute networks subnets describe alpine-subnet --region="$REGION" --project="$PROJECT" >/dev/null 2>&1 || gcloud compute networks subnets create alpine-subnet --network=alpine-vpc --region="$REGION" --range=10.72.0.0/26 --enable-private-ip-google-access --project="$PROJECT"
bq --project_id="$PROJECT" show "$PROJECT:alpine_final" >/dev/null 2>&1 || bq --project_id="$PROJECT" --location="$REGION" mk --dataset "$PROJECT:alpine_final"
bq --project_id="$PROJECT" show "$PROJECT:alpine_final.arrivals" >/dev/null 2>&1 || bq --project_id="$PROJECT" mk --table --time_partitioning_field received_at --time_partitioning_expiration 2592000 "$PROJECT:alpine_final.arrivals" schema.json
# Dataset-scoped permission; no service account keys.
bq --project_id="$PROJECT" query --location="$REGION" --use_legacy_sql=false "GRANT \`roles/bigquery.dataEditor\` ON SCHEMA \`$PROJECT.alpine_final\` TO 'serviceAccount:alpine-worker@$PROJECT.iam.gserviceaccount.com'"
gcloud run deploy alpine-processor --source=. --region="$REGION" --project="$PROJECT" --service-account="alpine-worker@$PROJECT.iam.gserviceaccount.com" --no-allow-unauthenticated --min-instances=0 --max-instances=2 --cpu=1 --memory=256Mi --concurrency=4 --network=alpine-vpc --subnet=alpine-subnet --vpc-egress=all-traffic --set-env-vars="TABLE_ID=$PROJECT.alpine_final.arrivals"
URL=$(gcloud run services describe alpine-processor --region="$REGION" --project="$PROJECT" --format='value(status.url)')
gcloud run services add-iam-policy-binding alpine-processor --region="$REGION" --project="$PROJECT" --member="serviceAccount:alpine-push@$PROJECT.iam.gserviceaccount.com" --role=roles/run.invoker
gcloud iam service-accounts add-iam-policy-binding "alpine-push@$PROJECT.iam.gserviceaccount.com" --project="$PROJECT" --member="serviceAccount:service-$NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com" --role=roles/iam.serviceAccountTokenCreator
gcloud pubsub topics describe alpine-ocean --project="$PROJECT" >/dev/null 2>&1 || gcloud pubsub topics create alpine-ocean --project="$PROJECT"
gcloud pubsub subscriptions describe alpine-ocean-push --project="$PROJECT" >/dev/null 2>&1 || gcloud pubsub subscriptions create alpine-ocean-push --topic=alpine-ocean --push-endpoint="$URL/" --push-auth-service-account="alpine-push@$PROJECT.iam.gserviceaccount.com" --push-auth-token-audience="$URL" --project="$PROJECT"
echo "Deployed. Run bash demo.sh $PROJECT"
