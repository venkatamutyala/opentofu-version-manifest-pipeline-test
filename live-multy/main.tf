terraform {
  backend "local" {}
}

module "version_manifest" {
  source = "git::https://github.com/GlueOps/opentofu-module-version-manifest.git?ref=v0.1.0"
}

module "tenant_base" {
  source     = "git::https://github.com/venkatamutyala/opentofu-version-manifest-pipeline-test.git//modules/tenant-base?ref=v0.5.0"
  tenant_key = "test"
}

# Two clusters on one tag: OpenTofu clones the package once and copies it,
# without .git, for the second.
module "cluster_nonprod" {
  source       = "git::https://github.com/venkatamutyala/opentofu-version-manifest-pipeline-test.git//modules/captain-cluster?ref=v0.5.0"
  tenant_key   = "test"
  environments = ["nonprod"]
}

module "cluster_prod" {
  source       = "git::https://github.com/venkatamutyala/opentofu-version-manifest-pipeline-test.git//modules/captain-cluster?ref=v0.5.0"
  tenant_key   = "test"
  environments = ["prod", "dr"]
}

module "cluster_branch" {
  source       = "git::https://github.com/venkatamutyala/opentofu-version-manifest-pipeline-test.git//modules/captain-cluster?ref=feat/multy-change"
  tenant_key   = "test"
  environments = ["otel"]
}
