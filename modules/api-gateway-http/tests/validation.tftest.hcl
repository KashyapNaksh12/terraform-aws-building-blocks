mock_provider "aws" {}

run "plans_routes_and_integrations" {
  command = plan

  variables {
    name = "test-api"
    integrations = {
      backend = { uri = "arn:aws:lambda:us-east-1:123456789012:function:test" }
    }
    routes = {
      "GET /health" = { integration_key = "backend" }
    }
  }

  assert {
    condition     = aws_apigatewayv2_route.this["GET /health"].authorization_type == "NONE"
    error_message = "Routes should default to no authorization."
  }

  assert {
    condition     = aws_apigatewayv2_integration.this["backend"].integration_method == "POST"
    error_message = "Lambda proxy integrations should use POST by default."
  }
}

run "rejects_jwt_route_without_authorizer" {
  command = plan

  variables {
    name = "invalid-api"
    integrations = {
      backend = { uri = "arn:aws:lambda:us-east-1:123456789012:function:test" }
    }
    routes = {
      "GET /private" = { integration_key = "backend", authorization = "JWT" }
    }
  }

  expect_failures = [var.routes]
}
