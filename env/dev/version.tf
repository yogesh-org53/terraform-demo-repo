terraform {
  required_version = "1.16.4"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>6.0"
    }
  }
  backend "s3" {
    bucket       = "yogesh-terraform-bucket"
    region       = "ap-south-1"
    key          = "task/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
