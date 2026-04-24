resource "aws_api_gateway_rest_api" "public" {
  name = "${local.name_prefix}-${var.public_api_name}"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "execute-api:Invoke"
        Resource  = "*"
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-${var.public_api_name}"
    }
  )
}

resource "aws_api_gateway_resource" "public_proxy" {
  rest_api_id = aws_api_gateway_rest_api.public.id
  parent_id   = aws_api_gateway_rest_api.public.root_resource_id
  path_part   = "{proxy+}"
}

resource "aws_api_gateway_method" "public_proxy" {
  rest_api_id   = aws_api_gateway_rest_api.public.id
  resource_id   = aws_api_gateway_resource.public_proxy.id
  http_method   = "ANY"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "public_mock" {
  rest_api_id = aws_api_gateway_rest_api.public.id
  resource_id = aws_api_gateway_resource.public_proxy.id
  http_method = aws_api_gateway_method.public_proxy.http_method

  type = "MOCK"

  request_templates = {
    "application/json" = jsonencode({
      statusCode = 200
    })
  }
}

resource "aws_api_gateway_method_response" "public_200" {
  rest_api_id = aws_api_gateway_rest_api.public.id
  resource_id = aws_api_gateway_resource.public_proxy.id
  http_method = aws_api_gateway_method.public_proxy.http_method
  status_code = "200"
}

resource "aws_api_gateway_integration_response" "public_200" {
  rest_api_id = aws_api_gateway_rest_api.public.id
  resource_id = aws_api_gateway_resource.public_proxy.id
  http_method = aws_api_gateway_method.public_proxy.http_method
  status_code = aws_api_gateway_method_response.public_200.status_code

  response_templates = {
    "application/json" = jsonencode({
      message = "Public API reached through governed exposure path"
    })
  }
}

resource "aws_api_gateway_deployment" "public" {
  depends_on = [
    aws_api_gateway_integration.public_mock,
    aws_api_gateway_integration_response.public_200
  ]

  rest_api_id = aws_api_gateway_rest_api.public.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.public_proxy.id,
      aws_api_gateway_method.public_proxy.id,
      aws_api_gateway_integration.public_mock.id
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "public" {
  deployment_id = aws_api_gateway_deployment.public.id
  rest_api_id   = aws_api_gateway_rest_api.public.id
  stage_name    = var.environment

  tags = local.common_tags
}