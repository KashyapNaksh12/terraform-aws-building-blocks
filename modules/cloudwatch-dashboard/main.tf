resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = var.name
  dashboard_body = jsonencode({
    widgets = [for key in sort(keys(var.widgets)) : merge(var.widgets[key], { type = "metric" })]
  })
}
