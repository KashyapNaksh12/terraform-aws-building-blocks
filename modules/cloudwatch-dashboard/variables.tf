variable "name" {
  description = "Dashboard name"
  type        = string
}

variable "widgets" {
  description = "Map of metric widget definitions keyed by stable names; each value supplies x, y, width, height, and properties"
  type = map(object({
    x          = number
    y          = number
    width      = number
    height     = number
    properties = any
  }))
  default = {}

  validation {
    condition     = alltrue([for widget in values(var.widgets) : widget.x >= 0 && widget.y >= 0 && widget.width > 0 && widget.width <= 24 && widget.height > 0])
    error_message = "Widgets need non-negative x/y, positive height, and width from 1 through 24."
  }
}
