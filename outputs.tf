output "cluster_id" {
  value = random_pet.cluster.id
}

output "node_pool_names" {
  value = keys(module.node_pool)
}

output "placement" {
  value = module.waggle.placement
}
