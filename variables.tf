variable "aws_region" {
  description = "AWS region where the resources will be created."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project name used as prefix for resource names."
  type        = string
  default     = "api-exposure-governance"
}

variable "environment" {
  description = "Environment name, such as dev, staging, or prod."
  type        = string
  default     = "dev"
}

variable "public_api_name" {
  description = "Name of the public API Gateway."
  type        = string
  default     = "public-api"
}

variable "private_api_name" {
  description = "Name of the private API Gateway."
  type        = string
  default     = "private-api"
}

variable "vpc_id" {
  description = "VPC ID used for the private API Gateway access through VPC Endpoint."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs where the VPC Endpoint will be created."
  type        = list(string)
}

variable "vpc_endpoint_security_group_ids" {
  description = "Security Group IDs associated with the VPC Endpoint."
  type        = list(string)
}

variable "cloudfront_origin_custom_header_name" {
  description = "Custom header name used by CloudFront to identify trusted origin requests."
  type        = string
  default     = "X-Origin-Verify"
}

variable "cloudfront_origin_custom_header_value" {
  description = "Custom header value used by CloudFront to identify trusted origin requests."
  type        = string
  sensitive   = true
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access public API Gateway directly if required."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags applied to supported resources."
  type        = map(string)
  default     = {}
}