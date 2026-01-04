variable "gcp_project_id" {
  description = "GCP Project ID where resources will be created"
  type        = string
}

variable "gcp_region" {
  description = "GCP Region for resources"
  type        = string
  default     = "us-central1"
}

variable "sandbox_count" {
  description = "Number of isolated sandboxes to create"
  type        = number
  default     = 1

  validation {
    condition     = var.sandbox_count > 0 && var.sandbox_count <= 20
    error_message = "Sandbox count must be between 1 and 20."
  }
}
