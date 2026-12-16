resource "random_pet" "cluster" {
  prefix = var.cluster_name
}

module "cluster_metadata" {
  source = "git::https://github.com/cloudposse/terraform-null-label.git?ref=0.25.0"
  name   = var.cluster_name
}
