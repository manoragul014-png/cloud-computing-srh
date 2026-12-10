# --------------------------------------------------
# 1. Cloud Run serverless processor
# --------------------------------------------------

resource "google_cloud_run_v2_service" "processor" {
  name                = "alpine-processor"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = true

  scaling {
    max_instance_count = 5
  }

  template {
    service_account                  = google_service_account.alpine_worker.email
    timeout                          = "300s"
    max_instance_request_concurrency = 4

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      image = var.container_image

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "256Mi"
        }

        cpu_idle          = true
        startup_cpu_boost = true
      }

      env {
        name  = "TABLE_ID"
        value = "${var.project_id}.${google_bigquery_dataset.alpine.dataset_id}.${google_bigquery_table.arrivals.table_id}"
      }
    }

    vpc_access {
      egress = "ALL_TRAFFIC"

      network_interfaces {
        network    = google_compute_network.alpine_vpc.name
        subnetwork = google_compute_subnetwork.alpine_subnet.name
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  depends_on = [
    google_bigquery_dataset_iam_member.worker_editor
  ]
}

# --------------------------------------------------
# 2. Pub/Sub ocean freight topic
# --------------------------------------------------

resource "google_pubsub_topic" "ocean" {
  name = "alpine-ocean"

  lifecycle {
    prevent_destroy = true
  }
}

# --------------------------------------------------
# 3. Allow authenticated Cloud Run invocation
# --------------------------------------------------

resource "google_cloud_run_v2_service_iam_member" "push_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.processor.name

  role   = "roles/run.invoker"
  member = "serviceAccount:${google_service_account.alpine_push.email}"
}

# --------------------------------------------------
# 4. Allow Pub/Sub to generate authentication tokens
# --------------------------------------------------

resource "google_service_account_iam_member" "push_token_creator" {
  service_account_id = google_service_account.alpine_push.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.pubsub_agent
}

# --------------------------------------------------
# 5. Authenticated Pub/Sub push subscription
# --------------------------------------------------

resource "google_pubsub_subscription" "ocean_push" {
  name                       = "alpine-ocean-push"
  topic                      = google_pubsub_topic.ocean.id
  message_retention_duration = "604800s"

  push_config {
    push_endpoint = "${google_cloud_run_v2_service.processor.uri}/"

    oidc_token {
      service_account_email = google_service_account.alpine_push.email
      audience              = google_cloud_run_v2_service.processor.uri
    }
  }

  depends_on = [
    google_cloud_run_v2_service_iam_member.push_invoker,
    google_service_account_iam_member.push_token_creator
  ]

  lifecycle {
    prevent_destroy = true
  }
}
