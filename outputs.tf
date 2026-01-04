output "sandboxes" {
  description = "Details of all provisioned sandboxes"
  value = {
    for idx, sb in module.sandbox : idx => {
      name                  = sb.sandbox_name
      vpc_name              = sb.vpc_name
      subnet_cidr           = sb.subnet_cidr
      vm_internal_ip        = sb.vm_internal_ip
      vm_external_ip        = sb.vm_external_ip
      vm_name               = sb.vm_name
      service_account_email = sb.service_account_email
      db_instance_name      = sb.db_instance_name
      db_connection_name    = sb.db_connection_name
      db_private_ip         = sb.db_private_ip
      bigquery_dataset_id   = sb.bigquery_dataset_id
      bigquery_dataset_name = sb.bigquery_dataset_name
    }
  }
}

output "sandbox_count" {
  description = "Total number of sandboxes created"
  value       = var.sandbox_count
}

output "connection_instructions" {
  description = "How to connect to sandbox VMs"
  value       = "Use IAP to connect: gcloud compute ssh <vm-name> --zone=us-central1-a --tunnel-through-iap"
}
