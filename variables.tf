variable "cluster_name" {
  type = string
}

variable "node_pools" {
  type = list(object({
    name       = string
    node_count = number
  }))
}
