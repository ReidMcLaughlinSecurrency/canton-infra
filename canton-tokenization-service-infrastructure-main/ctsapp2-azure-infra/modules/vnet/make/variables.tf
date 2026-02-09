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
  description = "Name of the virtual network to be created or referenced. Used when provisioning a new VNet or selecting an existing one."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "address_space" {
  description = <<EOT
List of CIDR blocks defining the address space for the virtual network.
Supports multiple non-overlapping ranges to allow flexible subnetting and future expansion.
Example: ["10.0.0.0/16", "10.1.0.0/16"]
EOT
  type        = list(string)
}

variable "subnets" {
  description = <<EOT
List of subnet configurations to be created within the virtual network using the AVM module.

Each subnet object supports:
- `name`: Subnet name
- `address_prefixes`: List of CIDR blocks for the subnet
- `defaultOutboundAccess`: (Optional) Whether to enable default outbound internet access
- `delegation`: (Optional) Delegation block for service-specific integration

Example:
[
  {
    name              = "subnet-app"
    address_prefixes  = ["10.0.1.0/24"]
    defaultOutboundAccess = false
    delegation = {
      name = "delegation-app"
      service_delegation = {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
  }
]
EOT
  type = map(object({
    name                  = string
    address_prefixes      = list(string)
    defaultOutboundAccess = optional(bool)
    delegations = optional(list(object({
      name = string
      service_delegation = object({
        name    = string
        actions = optional(list(string))
      })
    })))
    private_endpoint_network_policies = optional(string)
  }))
}

variable "enable_telemetry" {
  description = "Enable telemetry for modules that support it."
  type        = bool
  default     = false
}
