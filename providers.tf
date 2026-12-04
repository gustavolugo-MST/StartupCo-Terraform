# Configure the AWS Provider
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
# Referenced this variable in the provider block
provider "aws" {
  region = var.aws_region
}