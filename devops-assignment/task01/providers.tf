# I am using floci to test this locally
provider "aws" {
  region            = var.region
  access_key        = "test"
  secret_key        = "test"
  s3_use_path_style = true

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true


  endpoints {
    s3       = "http://localhost:4566"
    ec2      = "http://localhost:4566"
    dynamodb = "http://localhost:4566"

  }
}

terraform {
  backend "s3" {
    bucket         = "statefiles"
    dynamodb_table = "statefiles-locks"
    region         = "us-east-1"
    key            = "task01/terraform.tfstate"
    encrypt        = true

    # Floci (local emulator) - the backend does not use the provider's settings
    access_key                  = "test"
    secret_key                  = "test"
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
    endpoints = {
      s3       = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
    }
  }
}
