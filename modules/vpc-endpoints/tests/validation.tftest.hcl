mock_provider "aws" {}

run "plans_interface_and_gateway_endpoints" {
  command = plan

  variables {
    vpc_id = "vpc-12345678"
    endpoints = {
      ssm = {
        service_name        = "com.amazonaws.us-east-1.ssm"
        subnet_ids          = ["subnet-a", "subnet-b"]
        security_group_ids  = ["sg-12345678"]
        private_dns_enabled = true
      }
      s3 = {
        service_name    = "com.amazonaws.us-east-1.s3"
        type            = "Gateway"
        route_table_ids = ["rtb-12345678"]
      }
    }
  }

  assert {
    condition     = aws_vpc_endpoint.interface["ssm"].private_dns_enabled
    error_message = "Interface endpoints should preserve the private DNS setting."
  }

  assert {
    condition     = length(keys(output.endpoint_ids)) == 2
    error_message = "Endpoint IDs should include both interface and gateway endpoints."
  }
}

run "rejects_gateway_endpoint_without_route_table" {
  command = plan

  variables {
    vpc_id = "vpc-12345678"
    endpoints = {
      s3 = {
        service_name = "com.amazonaws.us-east-1.s3"
        type         = "Gateway"
      }
    }
  }

  expect_failures = [var.endpoints]
}
