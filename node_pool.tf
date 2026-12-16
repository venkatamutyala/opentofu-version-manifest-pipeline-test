module "node_pool" {
  for_each     = { for np in var.node_pools : np.name => np }
  source       = "./modules/gluekube"
  cluster_name = random_pet.cluster.id
  name         = each.value.name
  node_count   = each.value.node_count
}

module "waggle" {
  source        = "./modules/waggle"
  desired_count = length(var.node_pools)
}
