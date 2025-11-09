terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.tag_project
      Environment = var.tag_environment
      ManagedBy   = var.tag_managed_by
      Owner       = var.tag_owner
    }
  }
}