terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}

variable "bucket_name" {
  type = string
}

resource "random_id" "bucket" {
  byte_length = 4
  prefix      = "${var.bucket_name}-"
}

output "bucket" {
  value = random_id.bucket.hex
}

output "module_version" {
  value = "0.1.0"
}
