locals {
  dashboard_query = regex(
    "(?is)CREATE\\s+OR\\s+REPLACE\\s+VIEW\\s+`[^`]+`\\s+AS\\s+(.+)",
    file("${path.module}/../business-dashboard.sql")
  )[0]
}

resource "google_bigquery_table" "business_dashboard" {
  dataset_id          = google_bigquery_dataset.alpine.dataset_id
  table_id            = "business_dashboard"
  deletion_protection = true

  view {
    query = trimsuffix(trimspace(replace(
      local.dashboard_query,
      "mano-515116.alpine_final.arrivals",
      "${var.project_id}.${google_bigquery_dataset.alpine.dataset_id}.${google_bigquery_table.arrivals.table_id}"
    )), ";")

    use_legacy_sql = false
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_monitoring_dashboard" "alpine" {
  dashboard_json = file("${path.module}/../monitoring-dashboard.json")
}
