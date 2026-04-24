resource "aws_cloudfront_distribution" "public_api" {
  enabled             = true
  comment             = "${local.name_prefix} public API distribution"
  default_root_object = ""

  origin {
    domain_name = "${aws_api_gateway_rest_api.public.id}.execute-api.${var.aws_region}.amazonaws.com"
    origin_id   = "public-api-gateway-origin"

    origin_path = "/${aws_api_gateway_stage.public.stage_name}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    custom_header {
      name  = var.cloudfront_origin_custom_header_name
      value = var.cloudfront_origin_custom_header_value
    }
  }

  default_cache_behavior {
    target_origin_id       = "public-api-gateway-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods  = ["GET", "HEAD", "OPTIONS"]

    compress = true

    forwarded_values {
      query_string = true

      headers = [
        "Authorization",
        "Content-Type"
      ]

      cookies {
        forward = "all"
      }
    }
  }

  web_acl_id = aws_wafv2_web_acl.cloudfront.arn

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = local.common_tags
}