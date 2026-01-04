output "vpc_id" {
  description = "The ID of the VPC"
  value       = google_compute_network.vpc.id
}

output "vpc_name" {
  description = "The name of the VPC"
  value       = google_compute_network.vpc.name
}

output "vpc_self_link" {
  description = "The self-link of the VPC"
  value       = google_compute_network.vpc.self_link
}

output "subnet_id" {
  description = "The ID of the subnet"
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_name" {
  description = "The name of the subnet"
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_cidr" {
  description = "The CIDR range of the subnet"
  value       = google_compute_subnetwork.subnet.ip_cidr_range
}

output "sandbox_name" {
  description = "The name of this sandbox"
  value       = var.sandbox_name
}

output "vm_internal_ip" {
  description = "Internal IP address of the VM"
  value       = google_compute_instance.vm.network_interface[0].network_ip
}

output "vm_external_ip" {
  description = "External IP address of the VM"
  value       = try(google_compute_instance.vm.network_interface[0].access_config[0].nat_ip, "")
}

output "vm_name" {
  description = "Name of the VM instance"
  value       = google_compute_instance.vm.name
}

output "service_account_email" {
  description = "Email of the service account"
  value       = google_service_account.sandbox_sa.email
}

output "db_instance_name" {
  description = "Cloud SQL instance name"
  value       = try(google_sql_database_instance.postgres.name, "")
}

output "db_connection_name" {
  description = "Cloud SQL connection name"
  value       = try(google_sql_database_instance.postgres.connection_name, "")
}

output "db_private_ip" {
  description = "Cloud SQL private IP address"
  value       = try(google_sql_database_instance.postgres.private_ip_address, "")
}

output "bigquery_dataset_id" {
  description = "BigQuery dataset ID"
  value       = google_bigquery_dataset.dataset.dataset_id
}

output "bigquery_dataset_name" {
  description = "BigQuery dataset friendly name"
  value       = google_bigquery_dataset.dataset.friendly_name
}
