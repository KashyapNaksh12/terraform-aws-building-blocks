variable "vpc_id" {
  description = "VPC that will contain the endpoints"
  type        = string
}

variable "endpoints" {
  description = "Endpoints keyed by stable names. Interface endpoints need subnet_ids; gateway endpoints need route_table_ids."
  type = map(object({
    service_name        = string
    type                = optional(string, "Interface")
    subnet_ids          = optional(set(string), [])
    route_table_ids     = optional(set(string), [])
    security_group_ids  = optional(set(string), [])
    private_dns_enabled = optional(bool, true)
    policy              = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for endpoint in values(var.endpoints) : contains(["Interface", "Gateway"], endpoint.type)])
    error_message = "Endpoint type must be Interface or Gateway."
  }

  validation {
    condition     = alltrue([for endpoint in values(var.endpoints) : endpoint.type == "Interface" ? length(endpoint.subnet_ids) > 0 : length(endpoint.route_table_ids) > 0])
    error_message = "Interface endpoints need subnet_ids; gateway endpoints need route_table_ids."
  }
}

variable "tags" {
  description = "Tags applied to all endpoints"
  type        = map(string)
  default     = {}
}
