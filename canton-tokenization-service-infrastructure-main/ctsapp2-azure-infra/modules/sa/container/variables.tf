variable "name" {
  description = "Name of the blob container"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{1,61}[a-z0-9])?$", var.name))
    error_message = "Container name must be 3-63 characters, lowercase letters, numbers, and hyphens only. Cannot start or end with a hyphen."
  }

  validation {
    condition     = !can(regex("--", var.name))
    error_message = "Container name cannot contain consecutive hyphens."
  }
}

variable "storage_account_id" {
  description = "ID of the storage account where the container will be created"
  type        = string

  validation {
    condition     = can(regex("^/subscriptions/[a-f0-9-]+/resourceGroups/.+/providers/Microsoft.Storage/storageAccounts/.+$", var.storage_account_id))
    error_message = "storage_account_id must be a valid Azure Storage Account resource ID."
  }
}

variable "container_access_type" {
  description = "Access level for the container (private, blob, or container)"
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "blob", "container"], var.container_access_type)
    error_message = "container_access_type must be one of: private, blob, or container."
  }
}

variable "metadata" {
  description = "Metadata key-value pairs for the container"
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.metadata : can(regex("^[a-zA-Z][a-zA-Z0-9_]*$", k))
    ])
    error_message = "Metadata keys must start with a letter and contain only letters, numbers, and underscores."
  }

  validation {
    condition = alltrue([
      for k, v in var.metadata : length(k) <= 128
    ])
    error_message = "Metadata keys must be 128 characters or less."
  }

  validation {
    condition = alltrue([
      for k, v in var.metadata : length(v) <= 256
    ])
    error_message = "Metadata values must be 256 characters or less."
  }
}