output "public_api_gateway_id" {
  description = "ID of the public API Gateway."
  value       = aws_api_gateway_rest_api.public.id
}

output "public_api_gateway_invoke_url" {
  description = "Invoke URL of the public API Gateway stage."
  value       = aws_api_gateway_stage.public.invoke_url
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = aws_cloudfront_distribution.public_api.id
}

output "cloudfront_distribution_domain_name" {
  description = "Domain name of the CloudFront distribution."
  value       = aws_cloudfront_distribution.public_api.domain_name
}

output "private_api_gateway_id" {
  description = "ID of the private API Gateway."
  value       = aws_api_gateway_rest_api.private.id
}

output "vpc_endpoint_id" {
  description = "ID of the VPC Endpoint used to access private API Gateway."
  value       = aws_vpc_endpoint.execute_api.id
}

output "waf_web_acl_arn" {
  description = "ARN of the CloudFront WAF Web ACL."
  value       = aws_wafv2_web_acl.cloudfront.arn
}