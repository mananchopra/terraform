resource "google_compute_instance" "vm" {
  name         = "${var.sandbox_name}-vm"
  machine_type = "e2-micro"
  zone         = "${var.region}-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      size  = 10
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id

    access_config {
    }
  }

  service_account {
    email  = google_service_account.sandbox_sa.email
    scopes = ["cloud-platform"]
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  tags = ["${var.sandbox_name}-vm"]

  depends_on = [
    google_service_account.sandbox_sa,
    google_compute_firewall.allow_internal,
    google_compute_firewall.allow_iap
  ]
}
