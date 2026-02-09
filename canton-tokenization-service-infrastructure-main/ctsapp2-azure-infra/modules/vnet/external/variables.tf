variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "name" {
  description = "Name of the virtual network to be created or referenced. Used when provisioning a new VNet or selecting an existing one."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}
