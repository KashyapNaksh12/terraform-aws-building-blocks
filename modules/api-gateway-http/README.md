# api-gateway-http

Creates an API Gateway v2 HTTP API, integrations, routes, and an auto-deploy stage. JWT routes can reference an authorizer created outside this module. Lambda integrations need a Lambda invoke permission allowing `apigateway.amazonaws.com` to invoke the function.

```hcl
module "api" {
  source = "git::https://github.com/KashyapNaksh12/terraform-aws-building-blocks.git//modules/api-gateway-http?ref=v1.5.0"

  name = "orders"
  integrations = {
    orders_lambda = {
      uri = aws_lambda_function.orders.invoke_arn
    }
  }
  routes = {
    "GET /orders" = { integration_key = "orders_lambda" }
    "POST /orders" = { integration_key = "orders_lambda", authorization = "AWS_IAM" }
  }
}
```

For HTTP proxy integrations, set `type = "HTTP_PROXY"`, provide the backend URL as `uri`, and set `method`. The `api_endpoint` output is the base URL; append the route path (and stage path for named stages).
