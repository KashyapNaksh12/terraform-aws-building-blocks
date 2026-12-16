variable "name" {
  description = "Name of the HTTP API"
  type        = string
}

variable "integrations" {
  description = "API integrations keyed by stable names"
  type = map(object({
    uri                    = string
    type                   = optional(string, "AWS_PROXY")
    method                 = optional(string, "POST")
    payload_format_version = optional(string, "2.0")
    timeout_milliseconds   = optional(number, 30000)
    connection_type        = optional(string, "INTERNET")
    connection_id          = optional(string)
    credentials_arn        = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for integration in values(var.integrations) : contains(["AWS_PROXY", "HTTP_PROXY"], integration.type)])
    error_message = "HTTP API integration type must be AWS_PROXY or HTTP_PROXY."
  }
}

variable "routes" {
  description = "Routes keyed by route key such as GET /health or ANY /{proxy+}"
  type = map(object({
    integration_key      = string
    authorization        = optional(string, "NONE")
    authorizer_id        = optional(string)
    authorization_scopes = optional(list(string), [])
  }))
  default = {}

  validation {
    condition     = alltrue([for route in values(var.routes) : contains(["NONE", "AWS_IAM", "JWT"], route.authorization)])
    error_message = "Route authorization must be NONE, AWS_IAM, or JWT."
  }

  validation {
    condition     = alltrue([for route in values(var.routes) : route.authorization != "JWT" || route.authorizer_id != null])
    error_message = "JWT routes must set authorizer_id."
  }

  validation {
    condition     = alltrue([for route in values(var.routes) : length(route.authorization_scopes) == 0 || route.authorization == "JWT"])
    error_message = "authorization_scopes can only be set on JWT routes."
  }
}

variable "stage_name" {
  description = "Stage name; use $default for the default stage"
  type        = string
  default     = "$default"
}

variable "access_log_destination_arn" {
  description = "Optional CloudWatch log group ARN for stage access logs"
  type        = string
  default     = null
}

variable "access_log_format" {
  description = "Access log format JSON; required when access logs are enabled"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to the API"
  type        = map(string)
  default     = {}
}
