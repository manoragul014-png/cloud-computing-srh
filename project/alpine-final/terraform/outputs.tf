output "project_id" {
  description = "Google Cloud project ID"
  value       = var.project_id
}

output "region" {
  description = "Deployment region"
  value       = var.region
}

output "cloud_run_url" {
  description = "Alpine Outdoor streaming processor URL"
  value       = google_cloud_run_v2_service.processor.uri
}

output "pubsub_topic" {
  description = "Ocean freight event ingestion topic"
  value       = google_pubsub_topic.ocean.name
}

output "bigquery_dataset" {
  description = "Alpine Outdoor analytics dataset"
  value       = google_bigquery_dataset.alpine.dataset_id
}

output "bigquery_table" {
  description = "Processed shipment arrival table"
  value       = google_bigquery_table.arrivals.table_id
}

output "business_dashboard_view" {
  description = "Business analytics dashboard view"
  value       = google_bigquery_table.business_dashboard.table_id
}

output "archive_bucket" {
  description = "Historical event archive bucket"
  value       = data.google_storage_bucket.raw_archive.name
}

output "vpc_network" {
  description = "Alpine Outdoor VPC network"
  value       = google_compute_network.alpine_vpc.name
}
