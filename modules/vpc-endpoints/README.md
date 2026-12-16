# vpc-endpoints

Creates interface, gateway, and Gateway Load Balancer endpoints in an existing VPC. Interface endpoint security groups are supplied by the caller; allow inbound TCP 443 from the clients that need the endpoint. AWS service names are region-specific (for example, `com.amazonaws.us-east-1.ssm`).

```hcl
module "endpoints" {
  source = "git::https://github.com/KashyapNaksh12/terraform-aws-building-blocks.git//modules/vpc-endpoints?ref=v1.5.0"

  vpc_id = module.vpc.vpc_id
  endpoints = {
    ssm = {
      service_name       = "com.amazonaws.us-east-1.ssm"
      subnet_ids         = toset(module.vpc.private_subnet_ids)
      security_group_ids = [aws_security_group.endpoints.id]
    }
    s3 = {
      service_name    = "com.amazonaws.us-east-1.s3"
      type            = "Gateway"
      route_table_ids = toset(module.vpc.private_route_table_ids)
    }
  }
}
```

Gateway endpoints use route table associations and do not support security groups or private DNS. Interface endpoint policies are optional; the default AWS policy applies when omitted.
