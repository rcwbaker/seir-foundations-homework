# Udemy "Terraform on AWS with SRE & IaC DevOps", Section 2, Steps 06-08 (videos 10-12)
# Terraform workflow + core commands: init -> validate -> plan -> apply -> destroy
# Changed from the course: my profile, region eu-west-1 (my homework region), current AL2023 AMI.

# Terraform Settings Block
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Provider Block
provider "aws" {
  profile = "seirfoundations" # credentials profile in ~/.aws/credentials
  region  = "eu-west-1"       # Ireland
}

# Resource Block
resource "aws_instance" "ec2demo" {
  ami           = "ami-01552ab9e4036d558" # Amazon Linux 2023, eu-west-1 (SSM: al2023-ami-kernel-default-x86_64, 2026-12-22)
  instance_type = "t3.micro"
  tags = {
    Name = "awstf-s2-ec2demo"
  }
}
