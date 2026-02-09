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
  description = "Base tags to apply to the dns resources"
  type        = map(string)
}

variable "vnet_name" {
  type        = string
  description = "vnet resource name"
}

variable "vnet_id" {
  type        = string
  description = "vnet resource id"
}

# Private DNS Zones to be linked with VNet
variable "private_zones" {
  description = "List of private DNS zones to link to this VNet"
  type = list(object({
    name                 = string # used for Terraform resource key / naming
    zone_name            = string
    rg_name              = string
    registration_enabled = optional(bool, false)
  }))
}
