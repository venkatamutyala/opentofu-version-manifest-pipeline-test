locals {
  nodes = { for i in range(var.node_count) : "${var.name}-${i}" => i }
}

module "waggle" {
  source        = "../waggle"
  desired_count = var.node_count
}

module "cloud_init" {
  source   = "git::https://github.com/cloudposse/terraform-null-label.git?ref=0.24.1"
  for_each = local.nodes
  name     = each.key
}

resource "null_resource" "cluster_node" {
  for_each = local.nodes

  triggers = {
    cluster   = var.cluster_name
    user_data = module.cloud_init[each.key].id
    placement = module.waggle.placement
  }
}
