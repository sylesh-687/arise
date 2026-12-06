region = "ap-south-1"

tags = {
  Environment = "dev"
  Owner       = "devops-team"
}


instances = {
  "web-01" = {
    instance_type    = "t3.micro"
    root_volume_type = "gp3"
    root_volume_size = 10
    key_name         = "kp-web-01"
  }
  "app-01" = {
    instance_type    = "t3.small"
    root_volume_type = "gp2"
    root_volume_size = 12
    key_name         = "kp-app-01"
  }
  "db-01" = {
    instance_type    = "m5.large"
    root_volume_type = "io2"
    root_volume_size = 50
    root_volume_iops = 3000
    key_name         = "kp-db-01"
    protected        = true # prevent_destroy
  }
  "batch-01" = {
    instance_type    = "t3.medium"
    root_volume_type = "io1"
    root_volume_size = 20
    root_volume_iops = 1000
    key_name         = "kp-batch-01"
  }
  "bastion-01" = {
    instance_type    = "t3a.nano"
    root_volume_type = "standard"
    root_volume_size = 8
    key_name         = "kp-bastion-01"
  }
}
