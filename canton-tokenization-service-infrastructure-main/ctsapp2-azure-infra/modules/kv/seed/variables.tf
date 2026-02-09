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

variable "id" {
  description = "Id of the key vault to be created or referenced."
  type        = string
}

variable "secrets" {
  description = "Map of secret names to seed Key Vault"
  type        = map(string)
  sensitive   = true
}
