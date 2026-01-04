module "sandbox" {
  source = "./modules/sandbox"
  count  = var.sandbox_count

  sandbox_name = "sandbox-${count.index}"
  region       = var.gcp_region
  subnet_cidr  = "10.${count.index}.0.0/24"
}
