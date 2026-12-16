terraform {
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "3.2.4"
    }
  }
}

variable "tenant_key" {
  type = string
}

variable "environments" {
  type = list(string)
}

module "loki_s3" {
  source      = "../multy-s3-bucket/0.1.0"
  bucket_name = "${var.tenant_key}-loki"
}

module "kubernetes_versions" {
  for_each    = toset(var.environments)
  source      = "../kubernetes-versions/0.1.0"
  environment = each.value
}

module "argocd_helm_values" {
  for_each = toset(var.environments)
  source   = "git::https://github.com/cloudposse/terraform-null-label.git?ref=0.24.1"
  name     = "${var.tenant_key}-${each.value}"
}

resource "null_resource" "captain" {
  for_each = toset(var.environments)

  triggers = {
    values  = module.argocd_helm_values[each.value].id
    version = module.kubernetes_versions[each.value].version
    loki    = module.loki_s3.bucket
  }
}

output "environments" {
  value = var.environments
}

output "tenant_key" {
  value = var.tenant_key
}
