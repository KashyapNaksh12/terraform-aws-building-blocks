mock_provider "aws" {}

run "plans_parameter_paths" {
  command = plan

  variables {
    path_prefix = "/test/app"
    parameters = {
      LOG_LEVEL = { value = "info" }
      DB_PASSWORD = {
        value = "example-only"
        type  = "SecureString"
      }
    }
  }

  assert {
    condition     = output.parameter_names["LOG_LEVEL"] == "/test/app/LOG_LEVEL"
    error_message = "Parameters should be placed beneath path_prefix."
  }

  assert {
    condition     = length(output.parameter_arns) == 2
    error_message = "Each configured parameter should have an ARN output."
  }
}

run "rejects_unsupported_parameter_type" {
  command = plan

  variables {
    path_prefix = "/test/app"
    parameters = {
      INVALID = { value = "x", type = "Unsupported" }
    }
  }

  expect_failures = [var.parameters]
}
