# --------------------------------------------------
# 1. Pub/Sub permission to write raw archive files
# --------------------------------------------------

resource "google_storage_bucket_iam_member" "archive_writer" {
  bucket = data.google_storage_bucket.raw_archive.name
  role   = "roles/storage.objectCreator"
  member = local.pubsub_agent
}

# --------------------------------------------------
# 2. Pub/Sub permission to read bucket metadata
# --------------------------------------------------

resource "google_storage_bucket_iam_member" "archive_reader" {
  bucket = data.google_storage_bucket.raw_archive.name
  role   = "roles/storage.legacyBucketReader"
  member = local.pubsub_agent
}

# --------------------------------------------------
# 3. Cloud Storage export subscription
# --------------------------------------------------

resource "google_pubsub_subscription" "ocean_archive" {
  name                       = "alpine-ocean-archive"
  topic                      = google_pubsub_topic.ocean.id
  ack_deadline_seconds       = 60
  message_retention_duration = "604800s"

  cloud_storage_config {
    bucket          = data.google_storage_bucket.raw_archive.name
    filename_prefix = "alpine-final/raw/"
    filename_suffix = ".jsonl"
    max_duration    = "60s"

    text_config {}
  }

  depends_on = [
    google_storage_bucket_iam_member.archive_writer,
    google_storage_bucket_iam_member.archive_reader
  ]

  lifecycle {
    prevent_destroy = true
  }
}
