# Alpine Outdoor - Infrastructure as Code
# Customer: SHP01
# Region: europe-west3
# Reference configuration for existing infrastructure

# --------------------------------------------------
# 1. Virtual Private Cloud
# --------------------------------------------------

resource "google_compute_network" "alpine_vpc" {
  name                    = "alpine-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_compute_subnetwork" "alpine_subnet" {
  name                     = "alpine-subnet"
  region                   = var.region
  ip_cidr_range            = var.subnet_cidr
  network                  = google_compute_network.alpine_vpc.id
  private_ip_google_access = true

  lifecycle {
    prevent_destroy = true
  }
}

# --------------------------------------------------
# 2. Dedicated service accounts
# --------------------------------------------------

resource "google_service_account" "alpine_worker" {
  account_id   = "alpine-worker"
  display_name = "Alpine Outdoor Cloud Run Worker"
}

resource "google_service_account" "alpine_push" {
  account_id   = "alpine-push"
  display_name = "Alpine Outdoor Pub/Sub Push"
}

# --------------------------------------------------
# 3. BigQuery analytical dataset
# --------------------------------------------------

resource "google_bigquery_dataset" "alpine" {
  dataset_id                 = "alpine_final"
  location                   = var.region
  description                = "Alpine Outdoor freight analytics"
  delete_contents_on_destroy = false

  lifecycle {
    prevent_destroy = true
  }
}

# --------------------------------------------------
# 4. Shipment arrivals table
# --------------------------------------------------

resource "google_bigquery_table" "arrivals" {
  dataset_id          = google_bigquery_dataset.alpine.dataset_id
  table_id            = "arrivals"
  schema              = file("${path.module}/../schema.json")
  deletion_protection = true

  time_partitioning {
    type          = "DAY"
    field         = "received_at"
    expiration_ms = 2592000000
  }

  lifecycle {
    prevent_destroy = true
  }
}

# --------------------------------------------------
# 5. Dataset-level IAM permissions
# --------------------------------------------------

resource "google_bigquery_dataset_iam_member" "worker_editor" {
  dataset_id = google_bigquery_dataset.alpine.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.alpine_worker.email}"
}

# --------------------------------------------------
# 6. Reference existing Cloud Storage bucket
# --------------------------------------------------

data "google_storage_bucket" "raw_archive" {
  name = var.raw_bucket_name
}

# --------------------------------------------------
# 7. Reference existing Google Cloud project
# --------------------------------------------------

data "google_project" "current" {
  project_id = var.project_id
}

locals {
  pubsub_agent = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}
