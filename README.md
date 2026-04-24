# AWS API Exposure Governance with Terraform

## Overview

This project demonstrates a secure API exposure strategy on AWS using Terraform.

The goal is to separate public and private APIs, protect external traffic with CloudFront and AWS WAF, and keep internal API communication private through API Gateway Private Endpoints and VPC Endpoints.

This project is not intended to be fully production-ready. Its purpose is to demonstrate Terraform skills, AWS architecture knowledge, and API exposure governance patterns.

---

## Architecture

![API Architecture](examples/docs/api-as-a-product.png)

---

## Problem Statement

The original architecture exposes APIs through a public path, even when some APIs are intended only for internal usage.

This creates some risks:

- Internal APIs may be unnecessarily exposed to the internet
- Internal traffic may traverse public paths
- API Gateway endpoints may be accessed directly, bypassing CloudFront and WAF
- There is no clear separation between public and private API consumers

---

## Proposed Architecture

```text
Public Traffic
Internet Client
      ↓
CloudFront
      ↓
AWS WAF
      ↓
API Gateway Regional
      ↓
Backend Integration


Private Traffic
Internal Workload
      ↓
VPC Endpoint for execute-api
      ↓
API Gateway Private Endpoint
      ↓
Backend Integration
```

---

## What This Terraform Project Creates

- Public API Gateway using a Regional endpoint
- Private API Gateway using a Private endpoint
- VPC Interface Endpoint for `execute-api`
- CloudFront distribution for public API exposure
- AWS WAF Web ACL attached to CloudFront
- Custom origin header from CloudFront to API Gateway
- Resource policy for private API access through VPC Endpoint
- Reusable variables, tags, and outputs

---

## Design Goals

- Separate public and private APIs
- Reduce public exposure
- Keep internal traffic private
- Protect external API traffic with CloudFront and WAF
- Prevent or reduce direct API Gateway bypass
- Keep the Terraform code simple and reusable

---

## Public API Flow

```text
Internet Client
      ↓
CloudFront
      ↓
AWS WAF
      ↓
API Gateway Regional
      ↓
Backend
```

The public API is exposed through CloudFront and protected by AWS WAF.

CloudFront forwards traffic to a Regional API Gateway and injects a custom origin verification header.

---

## Private API Flow

```text
Internal Workload
      ↓
VPC Endpoint
      ↓
API Gateway Private Endpoint
      ↓
Backend
```

The private API is not exposed directly to the public internet.

It is accessible only through a VPC Endpoint for `execute-api`.

---

## Why Separate Public and Private APIs?

Separating public and private APIs improves security and governance.

### Benefits

- Reduces attack surface
- Keeps internal communication private
- Avoids unnecessary internet routing
- Allows different security controls per API type
- Improves clarity between internal and external consumers

---

## VPC Endpoint for Internal APIs

The module creates an Interface VPC Endpoint for:

```text
execute-api
```

This allows private workloads to call API Gateway Private APIs without traversing the public internet.

---

## Private API Gateway Resource Policy

The private API Gateway uses a resource policy based on:

```text
aws:SourceVpce
```

This ensures that only requests coming from the approved VPC Endpoint can invoke the private API.

---

## CloudFront and WAF

CloudFront is used as the public entry point for external API traffic.

AWS WAF is attached to CloudFront and includes:

- AWS Managed Common Rule Set
- Rate-based rule for abusive traffic patterns

This helps reduce exposure to common web attacks and excessive request rates.

---

## API Gateway Bypass Protection

A common weakness in public API architectures is that clients may try to call the API Gateway endpoint directly.

To reduce this risk, CloudFront injects a custom origin header:

```text
X-Origin-Verify
```

In a production implementation, this header should be validated by:

- Lambda Authorizer
- Backend service
- Regional WAF rule
- Custom authorization layer

This ensures that requests are processed only when they come through the intended CloudFront path.

---

## Example Usage

```hcl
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
```

---

## Design Decisions

### 1. Regional API Gateway for Public APIs

A Regional API Gateway is used for public APIs and exposed through CloudFront.

This keeps edge protection centralized in CloudFront and WAF.

---

### 2. Private API Gateway for Internal APIs

Internal APIs use Private API Gateway endpoints.

This avoids exposing internal services to the internet.

---

### 3. VPC Endpoint for Private Access

The VPC Endpoint enables internal workloads to consume private APIs using AWS private networking.

---

### 4. WAF at the Edge

WAF is attached to CloudFront to filter malicious or abusive traffic before it reaches API Gateway.

---

### 5. Custom Origin Header

CloudFront injects a custom header to help identify trusted requests.

This is useful as an additional layer to prevent direct API Gateway access.

---

### 6. Mock Integration

The public API uses a mock integration to keep the project focused on infrastructure and architecture, not application implementation.

---

## Assumptions

- Existing VPC, private subnets, and security groups are provided as input
- Backend integrations are represented as mock/example integrations
- The project focuses on Terraform and architecture validation
- Full production hardening would require additional controls
- CloudFront WAF resources are normally managed in `us-east-1`

---

## Future Improvements

- Add Lambda Authorizer for custom header validation
- Add regional WAF directly to API Gateway
- Add multiple CloudFront origins and path-based routing
- Add custom domain names and ACM certificates
- Add access logs for CloudFront, WAF, and API Gateway
- Add monitoring and alerting with CloudWatch
- Add CI/CD validation using `terraform fmt`, `validate`, and security scanning

---

## Validation

You can validate the Terraform configuration locally using:

```bash
terraform fmt -recursive
terraform init
terraform validate
```

This solution can be reviewed without being deployed to a live AWS environment.

---

## Summary

This project demonstrates a secure and scalable API exposure governance pattern on AWS.

It separates public and private APIs, protects external traffic with CloudFront and WAF, keeps internal communication private through VPC Endpoints, and provides controls to reduce direct API Gateway bypass risks.

---

## Author

André Santos