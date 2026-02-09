variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "name" {
  description = "Name of the Storage Account to be created."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]+$", var.name)) # Must be globally unique, lowercase, 3–24 chars, only letters + numbers
    error_message = "The name must contain only lowercase letters, numbers"
  }
}
