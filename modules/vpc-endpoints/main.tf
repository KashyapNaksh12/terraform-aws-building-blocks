locals {
  interface_endpoints = { for name, endpoint in var.endpoints : name => endpoint if endpoint.type == "Interface" }
  route_endpoints     = { for name, endpoint in var.endpoints : name => endpoint if endpoint.type != "Interface" }
}

resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoints

  vpc_id              = var.vpc_id
  service_name        = each.value.service_name
  vpc_endpoint_type   = each.value.type
  subnet_ids          = each.value.subnet_ids
  security_group_ids  = each.value.security_group_ids
  private_dns_enabled = each.value.private_dns_enabled
  policy              = each.value.policy
  tags                = merge(var.tags, { Name = each.key })
}

resource "aws_vpc_endpoint" "route" {
  for_each = local.route_endpoints

  vpc_id            = var.vpc_id
  service_name      = each.value.service_name
  vpc_endpoint_type = each.value.type
  route_table_ids   = each.value.route_table_ids
  policy            = each.value.policy
  tags              = merge(var.tags, { Name = each.key })
}
