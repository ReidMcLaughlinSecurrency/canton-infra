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
  description = "Name of the postgres"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "admin_username" {
  description = "Admin username for PostgreSQL."
  type        = string
}

variable "pg_version" {
  description = "PostgreSQL version."
  type        = string
  default     = "15"
}

variable "storage_mb" {
  description = "Storage size in MB for PostgreSQL."
  type        = number
  default     = 32768
}

variable "sku_name" {
  description = "SKU name for PostgreSQL Flexible Server."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "zone" {
  description = "Availability zone for PostgreSQL Flexible Server."
  type        = string
  default     = "1"
}

variable "public_network_access_enabled" {
  description = "Enable public network access for PostgreSQL Flexible Server."
  type        = bool
  default     = false
}

variable "ha_mode" {
  description = "High availability mode for PostgreSQL Flexible Server. Options are 'Disabled', 'ZoneRedundant', or 'SameZone'."
  type        = string
  default     = "Disabled"
}

variable "standby_availability_zone" {
  description = "The availability zone for the standby server in a high availability configuration. Required if ha_mode is 'ZoneRedundant' or 'SameZone'."
  type        = string
  default     = null
}

variable "databases" {
  description = "A list of databases to be created in the Aurora cluster"
  type        = list(string)
  default     = []
}

variable "extensions" {
  description = "A list of PostgreSQL extensions to allow-list on the Azure server."
  type        = list(string)
  default     = []
}

variable "delegated_subnet_id" {
  description = "delegated subnet id"
  type        = string
}

variable "kv_id" {
  type        = string
  description = "key vault id"
}

variable "private_domain_id" {
  type        = string
  description = "private dns zone id"
}

variable "private_domain_name" {
  type        = string
  description = "private dns zone name"
}
