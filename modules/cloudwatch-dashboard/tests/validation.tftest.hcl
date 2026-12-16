mock_provider "aws" {}

run "renders_metric_widget" {
  command = plan

  variables {
    name = "test-dashboard"
    widgets = {
      requests = {
        x = 0, y = 0, width = 12, height = 6
        properties = {
          title   = "Requests"
          region  = "us-east-1"
          metrics = [["AWS/Lambda", "Invocations", "FunctionName", "test"]]
          period  = 300
          stat    = "Sum"
        }
      }
    }
  }

  assert {
    condition     = jsondecode(output.dashboard_body).widgets[0].properties.title == "Requests"
    error_message = "Dashboard JSON should include the configured metric widget."
  }
}

run "rejects_widget_width_over_24" {
  command = plan

  variables {
    name = "invalid-dashboard"
    widgets = {
      invalid = {
        x          = 0, y = 0, width = 25, height = 6
        properties = {}
      }
    }
  }

  expect_failures = [var.widgets]
}
