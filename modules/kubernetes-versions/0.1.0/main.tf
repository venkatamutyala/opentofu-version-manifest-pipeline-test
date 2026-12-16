variable "environment" {
  type = string
}

output "version" {
  value = "${var.environment}-1.34"
}
