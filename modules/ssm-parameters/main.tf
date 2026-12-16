resource "aws_ssm_parameter" "this" {
  for_each = var.parameters

  name        = format("%s/%s", trimsuffix(var.path_prefix, "/"), trimsuffix(each.key, "/"))
  description = each.value.description
  type        = each.value.type
  value       = each.value.value
  key_id      = each.value.type == "SecureString" ? (each.value.key_id != null ? each.value.key_id : var.default_kms_key_id) : null
  tier        = each.value.tier
  overwrite   = each.value.overwrite
  data_type   = each.value.data_type

  tags = merge(var.tags, each.value.tags, { Name = "${trimsuffix(var.path_prefix, "/")}/${trimsuffix(each.key, "/")}" })
}
