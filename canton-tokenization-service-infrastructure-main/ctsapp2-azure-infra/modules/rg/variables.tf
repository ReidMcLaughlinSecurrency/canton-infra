variable "name" {
  type        = string
  description = "Name of the resource group to be created. Must be lowercase, alphanumeric, and may include hyphens."

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "location" {
  description = "Azure region where the Resource Group should be created"
  type        = string
  validation {
    condition     = can(regex("^(eastus|westus|centralus|eastus2|westeurope|northeurope|uksouth|ukwest|southeastasia|australiaeast|japaneast)$", var.location))
    error_message = "Invalid location. Please provide a valid Azure region (e.g., eastus, westeurope, uksouth)."
  }
}

variable "tags" {
  type        = map(string)
  description = "Base tags to apply to the resources"
}

variable "network_watcher" {
  type        = bool
  description = "Flag to create a new network watcher"
  default     = false
}
