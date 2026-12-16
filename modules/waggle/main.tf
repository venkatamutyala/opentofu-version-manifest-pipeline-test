variable "desired_count" {
  type = number
}

resource "random_id" "placement" {
  byte_length = 4

  keepers = {
    desired_count = var.desired_count
  }
}

output "placement" {
  value = random_id.placement.hex
}
