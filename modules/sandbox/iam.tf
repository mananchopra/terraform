resource "google_service_account" "sandbox_sa" {
  account_id   = "${var.sandbox_name}-sa"
  display_name = "Service Account for ${var.sandbox_name}"
}

resource "google_project_iam_member" "sandbox_sa_compute" {
  project = data.google_project.current.project_id
  role    = "roles/compute.instanceAdmin.v1"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_project_iam_member" "sandbox_sa_storage" {
  project = data.google_project.current.project_id
  role    = "roles/storage.objectViewer"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_project_iam_member" "sandbox_sa_bigquery" {
  project = data.google_project.current.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

data "google_project" "current" {}
