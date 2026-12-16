terraform {
  backend "local" {}
}

module "version_manifest" {
  source = "git::https://github.com/GlueOps/opentofu-module-version-manifest.git?ref=v0.1.0"
}

module "captain" {
  source       = "git::https://github.com/venkatamutyala/opentofu-version-manifest-pipeline-test?ref=v0.3.0"
  cluster_name = "test"

  node_pools = [
    { name = "master", node_count = 1 },
    { name = "worker", node_count = 2 },
  ]
}

output "manifest" {
  value = module.version_manifest.manifest
}
