terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_s3_bucket" "demo" {
  bucket = "arsal-remote-backend-demo-123456789012"

  tags = {
    Name        = "arsal-remote-backend-demo"
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = "Arsal"
  }
}
