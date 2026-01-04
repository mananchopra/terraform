resource "google_compute_network" "vpc" {
  name                    = "${var.sandbox_name}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  description             = "Isolated VPC for ${var.sandbox_name}"
}

resource "google_compute_subnetwork" "subnet" {
  name                     = "${var.sandbox_name}-subnet"
  ip_cidr_range            = var.subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  description              = "Private subnet for ${var.sandbox_name}"
  private_ip_google_access = true
}
