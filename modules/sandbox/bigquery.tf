resource "google_bigquery_dataset" "dataset" {
  dataset_id    = "${replace(var.sandbox_name, "-", "_")}_dataset"
  friendly_name = "${var.sandbox_name} Dataset"
  description   = "BigQuery dataset for ${var.sandbox_name}"
  location      = "US"

  access {
    role          = "OWNER"
    user_by_email = google_service_account.sandbox_sa.email
  }

  access {
    role          = "OWNER"
    special_group = "projectOwners"
  }

  access {
    role          = "READER"
    special_group = "projectReaders"
  }
}
