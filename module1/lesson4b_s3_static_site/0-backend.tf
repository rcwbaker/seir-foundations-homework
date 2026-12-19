terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # latest major version of the AWS provider
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Reuses my existing state bucket (created in the class 5 bootstrap, eu-west-1).
  # Only the key is new, so this project gets its own state file.
  backend "s3" {
    bucket       = "seir-tfstate-XXXXXXXXXXXX-ronniebaker"
    key          = "s3-static-site/terraform.tfstate"
    region       = "eu-west-1" # where the state bucket lives, not where the site is built
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-west-2" # lab requirement

  default_tags {
    tags = {
      Project = "s3-static-site"
      Owner   = "RonnieBaker"
    }
  }
}
