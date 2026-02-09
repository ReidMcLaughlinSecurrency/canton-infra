variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "name" {
  description = "Name of the key vault to be created or referenced. Used when provisioning a new key vault or selecting an existing one."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name)) # Key Vault name must be 3-24 character
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "secrets" {
  description = "List of secret names to sync from source Key Vault"
  type        = list(string)
}
