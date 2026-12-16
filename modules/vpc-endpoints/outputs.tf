output "endpoint_ids" {
  description = "VPC endpoint IDs keyed by the endpoint keys supplied in endpoints"
  value = merge(
    { for name, endpoint in aws_vpc_endpoint.interface : name => endpoint.id },
    { for name, endpoint in aws_vpc_endpoint.route : name => endpoint.id }
  )
}

output "endpoint_dns_entries" {
  description = "DNS entries for interface endpoints, keyed by endpoint name"
  value       = { for name, endpoint in aws_vpc_endpoint.interface : name => endpoint.dns_entry }
}
