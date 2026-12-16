variable "path_prefix" {
  description = "Common hierarchical path prefix, such as /prod/api"
  type        = string

  validation {
    condition     = startswith(var.path_prefix, "/") && length(var.path_prefix) > 1
    error_message = "path_prefix must begin with / and include a path name."
  }
}

variable "parameters" {
  description = "Parameters keyed by relative path, without the common path_prefix"
  type = map(object({
    value       = string
    type        = optional(string, "String")
    description = optional(string, "Managed by Terraform")
    key_id      = optional(string)
    tier        = optional(string, "Standard")
    overwrite   = optional(bool, true)
    data_type   = optional(string, "text")
    tags        = optional(map(string), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for parameter in values(var.parameters) : contains(["String", "StringList", "SecureString"], parameter.type)])
    error_message = "Parameter type must be String, StringList, or SecureString."
  }

  validation {
    condition     = alltrue([for parameter in values(var.parameters) : contains(["Standard", "Advanced", "Intelligent-Tiering"], parameter.tier)])
    error_message = "Parameter tier must be Standard, Advanced, or Intelligent-Tiering."
  }
}

variable "default_kms_key_id" {
  description = "Default KMS key ID or ARN for SecureString parameters"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every parameter"
  type        = map(string)
  default     = {}
}
