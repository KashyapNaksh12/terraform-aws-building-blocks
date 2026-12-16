output "parameter_arns" {
  description = "Parameter ARNs keyed by relative parameter path"
  value       = { for key, parameter in aws_ssm_parameter.this : key => parameter.arn }
}

output "parameter_names" {
  description = "Fully qualified parameter names keyed by relative path"
  value       = { for key, parameter in aws_ssm_parameter.this : key => parameter.name }
}

output "parameter_versions" {
  description = "Current parameter versions keyed by relative path"
  value       = { for key, parameter in aws_ssm_parameter.this : key => parameter.version }
}
