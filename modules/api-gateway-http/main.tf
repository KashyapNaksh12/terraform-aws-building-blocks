resource "aws_apigatewayv2_api" "this" {
  name          = var.name
  protocol_type = "HTTP"
  tags          = merge(var.tags, { Name = var.name })
}

resource "aws_apigatewayv2_integration" "this" {
  for_each = var.integrations

  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = each.value.type
  integration_uri        = each.value.uri
  integration_method     = each.value.method
  payload_format_version = each.value.type == "AWS_PROXY" ? each.value.payload_format_version : null
  timeout_milliseconds   = each.value.timeout_milliseconds
  connection_type        = each.value.connection_type
  connection_id          = each.value.connection_id
  credentials_arn        = each.value.credentials_arn
}

resource "aws_apigatewayv2_route" "this" {
  for_each = var.routes

  api_id               = aws_apigatewayv2_api.this.id
  route_key            = each.key
  target               = "integrations/${aws_apigatewayv2_integration.this[each.value.integration_key].id}"
  authorization_type   = each.value.authorization
  authorizer_id        = each.value.authorizer_id
  authorization_scopes = length(each.value.authorization_scopes) > 0 ? each.value.authorization_scopes : null
}

resource "aws_apigatewayv2_stage" "this" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = var.stage_name
  auto_deploy = true
  tags        = var.tags

  dynamic "access_log_settings" {
    for_each = var.access_log_destination_arn == null ? [] : [1]
    content {
      destination_arn = var.access_log_destination_arn
      format          = var.access_log_format
    }
  }

  lifecycle {
    precondition {
      condition     = var.access_log_destination_arn == null || var.access_log_format != null
      error_message = "access_log_format is required when access_log_destination_arn is set."
    }
  }
}
