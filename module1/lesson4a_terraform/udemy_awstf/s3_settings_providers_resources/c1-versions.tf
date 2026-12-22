# Section 3, Steps 02-04: Terraform Settings Block + Provider Block
terraform {
  required_version = ">= 1.6" # any Terraform 1.6 or newer
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  profile = "seirfoundations"
  region  = "eu-west-1"
}
