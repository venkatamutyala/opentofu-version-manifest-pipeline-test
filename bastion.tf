module "bastion_cloud_init" {
  source = "git::https://github.com/cloudposse/terraform-null-label.git?ref=0.24.1"
  name   = "${var.cluster_name}-bastion"
}

resource "null_resource" "bastion" {
  triggers = {
    id = module.bastion_cloud_init.id
  }
}
