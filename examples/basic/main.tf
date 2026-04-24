terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

module "api_exposure_governance" {
  source = "../../"

  aws_region   = "eu-west-1"
  project_name = "api-exposure-governance"
  environment  = "dev"

  public_api_name  = "public-api"
  private_api_name = "private-api"

  vpc_id = "vpc-xxxxxxxx"

  private_subnet_ids = [
    "subnet-xxxxxxxx",
    "subnet-yyyyyyyy"
  ]

  vpc_endpoint_security_group_ids = [
    "sg-xxxxxxxx"
  ]

  cloudfront_origin_custom_header_name  = "X-Origin-Verify"
  cloudfront_origin_custom_header_value = "change-me-with-a-secure-value"

  tags = {
    Owner      = "platform-team"
    Repository = "aws-api-exposure-governance-terraform"
  }
}