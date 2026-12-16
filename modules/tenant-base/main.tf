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

module "dnssec_key" {
  source = "git::https://github.com/cloudposse/terraform-null-label.git?ref=0.25.0"
  name   = var.tenant_key
}

module "primary_s3" {
  source      = "../multy-s3-bucket/0.2.0"
  bucket_name = "${var.tenant_key}-primary"
}

module "replica_s3" {
  source      = "../multy-s3-bucket/0.1.0"
  bucket_name = "${var.tenant_key}-replica"
}

resource "null_resource" "tenant" {
  triggers = {
    key     = module.dnssec_key.id
    primary = module.primary_s3.bucket
    replica = module.replica_s3.bucket
  }
}
