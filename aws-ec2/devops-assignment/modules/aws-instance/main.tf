data "aws_ami" "ami" {
  count       = var.ami_id == null ? 1 : 0
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

locals {

  unprotected_instances = { for name, config in var.instances : name => config if !config.protected }
  protected_instances   = { for name, config in var.instances : name => config if config.protected }

  instance_tags = {
    for name, cfg in var.instances :
    name => merge(var.tags, try(cfg.tags, {}), { Name = name })
  }

  ami_id = var.ami_id != null && var.ami_id != "" ? var.ami_id : data.aws_ami.ami[0].id

}


resource "aws_instance" "unprotected_instances" {
  for_each      = local.unprotected_instances
  ami           = local.ami_id
  instance_type = each.value.instance_type
  key_name      = each.value.key_name

  root_block_device {
    volume_type = each.value.root_volume_type
    volume_size = each.value.root_volume_size
    iops        = each.value.root_volume_iops
  }
  tags = local.instance_tags[each.key]
}

resource "aws_instance" "protected_instances" {
  for_each      = local.protected_instances
  ami           = local.ami_id
  instance_type = each.value.instance_type
  key_name      = each.value.key_name

  root_block_device {
    volume_type = each.value.root_volume_type
    volume_size = each.value.root_volume_size
    iops        = each.value.root_volume_iops
  }
  tags = local.instance_tags[each.key]

  lifecycle {
    prevent_destroy = true
  }


}
