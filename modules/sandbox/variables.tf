variable "sandbox_name" {
  description = "Unique name for this sandbox (e.g., sandbox-0, sandbox-1)"
  type        = string
}

variable "region" {
  description = "GCP region for the sandbox resources"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet (e.g., 10.0.0.0/24)"
  type        = string
}
