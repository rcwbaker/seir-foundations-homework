# Lab 1 - AWS authentication test
# Terraform uses the AWS CLI credentials (run `aws configure` / set AWS_PROFILE).
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
