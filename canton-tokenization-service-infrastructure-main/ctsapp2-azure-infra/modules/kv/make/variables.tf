variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "rg_id" {
  description = "ID of the resource group"
  type        = string
}

variable "rg_location" {
  description = "Location of the resource group"
  type        = string
}

variable "tags" {
  description = "Base tags to apply to the key vault resources"
  type        = map(string)
}

variable "name" {
  description = "Name of the key vault to be created or referenced. Used when provisioning a new key vault or selecting an existing one."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name)) # Key Vault name must be 3-24 character
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}
