module "task01" {
  source    = "../modules/aws-instance"
  instances = var.instances
  tags      = var.tags
  ami_id    = var.ami_id
}
