output "api_id" {
  description = "API Gateway HTTP API ID"
  value       = aws_apigatewayv2_api.this.id
}

output "api_endpoint" {
  description = "Base invoke URL for the HTTP API"
  value       = aws_apigatewayv2_api.this.api_endpoint
}

output "stage_arn" {
  description = "ARN of the deployed API stage"
  value       = aws_apigatewayv2_stage.this.arn
}

output "integration_ids" {
  description = "Integration IDs keyed by integration name"
  value       = { for name, integration in aws_apigatewayv2_integration.this : name => integration.id }
}
