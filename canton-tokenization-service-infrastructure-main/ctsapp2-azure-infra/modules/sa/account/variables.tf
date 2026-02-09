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
  description = "Base tags to apply to the VNet resources"
  type        = map(string)
}

variable "name" {
  description = "Name of the Storage Account to be created."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]+$", var.name)) # Must be globally unique, lowercase, 3–24 chars, only letters + numbers
    error_message = "The name must contain only lowercase letters, numbers"
  }
}

variable "account_tier" {
  description = "Storage Account performance tier"
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "Storage account tier must be either Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Replication type for the Storage Account"
  type        = string
  default     = "LRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "Replication type must be one of: LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS."
  }
}

variable "cross_tenant_replication_enabled" {
  description = "Enable cross-tenant replication for the storage account."
  type        = bool
  default     = true
}
