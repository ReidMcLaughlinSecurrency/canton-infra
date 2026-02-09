# SUBSCRIPTION VARIABLES

variable "subscription_id" {
  type        = string
  description = "Target Subscription ID where is located"
  default     = null
}

variable "subscription_spoke_id" {
  type        = string
  description = "Spoke Subscription ID where is located"
  default     = null
}

variable "subscription_hub_id" {
  type        = string
  description = "Hub Subscription ID where is located"
  default     = null
}

variable "subscription_dns_hub_id" {
  type        = string
  description = "DNS Hub Subscription ID where is located"
  default     = null
}

variable "subscription_vault_hub_id" {
  type        = string
  description = "Vault Hub Subscription ID where is located"
  default     = null
}

variable "subscription_storage_hub_id" {
  type        = string
  description = "Storage Hub Subscription ID where is located"
  default     = null
}

variable "subscription_telemetry_hub_id" {
  type        = string
  description = "Telemetry Hub Subscription ID where is located"
  default     = null
}

variable "subscription_deployer_hub_id" {
  type        = string
  description = "Deployer Hub Subscription ID where is located"
  default     = null
}

# GENERAL VARIABLES
variable "prefix" {
  type        = string
  description = "Prefix"
}

variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  description = <<EOT
Environment name used to distinguish deployment stages and contexts.
Choose one of the following 3-letter codes:

- dev  : Developer sandbox for active coding and debugging
- qa   : Quality Assurance for functional and regression testing
- uat  : User Acceptance Testing for business validation
- stg  : Staging environment mirroring production
- prd  : Production environment for live traffic
- int  : Integration testing across systems or components
- tst  : General-purpose testing, often automated
- pre  : Pre-production, often used before go-live
- lab  : Experimental or research setups
- drp  : Disaster Recovery or failover environment
- hot  : Hotfix validation for urgent patches
- sim  : Simulation of external systems or behaviors
- ops  : Operational tooling and automation
- loc  : Local development on individual machines
- wrk  : Work-in-progress or personal sandbox
- dbg  : Debugging-focused environment
- clt  : Client-specific deployment or preview
- ext  : External-facing staging or review
- dem  : Demo or showcase environment
- rev  : Review by client or stakeholders
- poc  : Proof of Concept for early validation

Use these codes consistently across modules, naming schemas, and workspaces to ensure clarity and maintainability.
EOT
  type        = string
  validation {
    condition     = can(regex("^(dev|qa|uat|stg|prd|int|tst|pre|lab|drp|hot|sim|ops|loc|wrk|dbg|clt|ext|dem|rev|poc)$", var.environment))
    error_message = "Environment must be one of: dev, qa, uat, stg, prd, int, tst, pre, lab, drp, hot, sim, ops, loc, wrk, dbg, clt, ext, dem, rev, poc."
  }
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "location" {
  description = "Azure region where the Resource Group should be created"
  type        = string
  default     = "eastus"
  validation {
    condition     = can(regex("^(eastus|westus|centralus|eastus2|westeurope|northeurope|uksouth|ukwest|southeastasia|australiaeast|japaneast)$", var.location))
    error_message = "Invalid location. Please provide a valid Azure region (e.g., eastus, westeurope, uksouth)."
  }
}

# RESOURCE GROUP VARIABLES
variable "rg_network_watcher" {
  type        = bool
  description = "Flag to create a new network watcher"
  default     = false
}

# VNET VARIABLES
variable "vnet_create" {
  type        = bool
  description = "Flag to create a new Vnet"
  default     = true
}

variable "vnet_external_name" {
  description = "Use an external VNet name instead of creating a new one. Leave empty to create new."
  type        = string
  default     = ""
}

variable "vnet_external_rg_name" {
  description = "Use an existing VNet resource group name"
  type        = string
  default     = ""
}

variable "vnet_cidr_block" {
  description = "Address space for the VNet."
  type        = string
}

variable "vnet_database_subnet_address_space" {
  description = "Postgres database subnet (/28). Only used if postgres_create = true."
  type        = string
  default     = null
}

variable "vnet_enable_telemetry" {
  description = "Enable telemetry for modules that support it."
  type        = bool
  default     = false
}

variable "vnet_defaultOutboundAccess" {
  description = "Enable default outbound access for AKS clusters."
  type        = bool
  default     = true
}

# VNET Peering
# Array of objects for multiple peerings
variable "vnet_peerings" {
  type = list(object({
    hub       = string
    vnet_id   = string
    rg_name   = string
    vnet_name = string
  }))
  description = "List of VNets to peer with"
  default     = []
  validation {
    condition = alltrue([
      for v in var.vnet_peerings : contains(["telemetry", "deployer"], v.hub)
    ])
    error_message = "Each peering 'hub' must be one of: telemetry or deployer."
  }
}

variable "storage_external_name" {
  description = "Name of existing external storage account"
  type        = string
  default     = ""
}

variable "storage_external_rg_name" {
  description = "Resource group name of existing external storage account"
  type        = string
  default     = ""
}

variable "storage_create" {
  type        = bool
  description = "Flag to create a new Storage Account"
  default     = false
}

variable "storage_account_tier" {
  description = "Storage Account performance tier"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.storage_account_tier)
    error_message = "Storage account tier must be either Standard or Premium."
  }
}

variable "storage_account_replication_type" {
  description = "Replication type for the Storage Account"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.storage_account_replication_type)
    error_message = "Replication type must be one of: LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS."
  }
}

variable "storage_cross_tenant_replication_enabled" {
  description = "Enable cross-tenant replication for the storage account."
  type        = bool
  default     = true
}

variable "storage_containers" {
  description = "List of blob containers to create"
  type = list(object({
    name                  = string
    container_access_type = optional(string, "private")
    metadata              = optional(map(string), {})
  }))
  default = []

  validation {
    condition = alltrue([
      for v in var.storage_containers : can(regex("^[a-z0-9]([a-z0-9-]{1,61}[a-z0-9])?$", v.name))
    ])
    error_message = "Container names must be 3-63 characters, lowercase letters, numbers, and hyphens only."
  }

  validation {
    condition = alltrue([
      for v in var.storage_containers : contains(["private", "blob", "container"], v.container_access_type)
    ])
    error_message = "container_access_type must be one of: private, blob, or container."
  }

  validation {
    condition = alltrue([
      for v in var.storage_containers : !can(regex("--", v.name))
    ])
    error_message = "Container names cannot contain consecutive hyphens."
  }
}

variable "keyvault_create" {
  type        = bool
  description = "Flag to create a new key vault"
  default     = false
}

variable "keyvault_secrets" {
  description = "Map of secrets to seed to Key Vault"
  type        = map(any)
  default     = {}
}

variable "keyvault_source_name" {
  description = "Use an existing Key vault name instead of creating a new one. Leave empty to create new."
  type        = string
  default     = ""
}

variable "keyvault_source_secrets" {
  description = "List of secret names to sync from source Key Vault"
  type        = list(string)
  default     = []
}

variable "keyvault_source_rg" {
  description = "Resource group of the source Azure Key Vault"
  type        = string
  default     = ""
}

variable "dns_public_zones" {
  description = "public DNS zones for Azure DNS to be created"
  type = list(object({
    zone_name           = string
    parent_zone_name    = string
    parent_zone_rg_name = optional(string, null)
  }))
  default = []
}

variable "dns_private_zones" {
  description = "Private DNS zones for Azure DNS to be created"
  type = list(object({
    zone_name        = string
    parent_zone_name = string
  }))
  default = []
}

variable "dns_hub_private_zones" {
  description = "List of Hub private DNS zones to link to this VNet"
  type = list(object({
    hub                  = string
    name                 = string
    zone_name            = string
    rg_name              = string
    registration_enabled = optional(bool, false)
  }))
  default = []
  validation {
    condition = alltrue([
      for v in var.dns_hub_private_zones : contains(["telemetry", "deployer"], v.hub)
    ])
    error_message = "Each private zones 'hub' must be one of: telemetry or deployer."
  }
}

variable "postgres_create" {
  type        = bool
  description = "Flag to create a postgres"
  default     = false
}

variable "postgres_admin_username" {
  description = "Admin username for PostgreSQL."
  type        = string
}

variable "postgres_version" {
  description = "PostgreSQL version."
  type        = string
  default     = "15"
}

variable "postgres_storage_mb" {
  description = "Storage size in MB for PostgreSQL."
  type        = number
  default     = 32768
}

variable "postgres_sku_name" {
  description = "SKU name for PostgreSQL Flexible Server."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "postgres_zone" {
  description = "Availability zone for PostgreSQL Flexible Server."
  type        = string
  default     = "1"
}

variable "postgres_public_network_access_enabled" {
  description = "Enable public network access for PostgreSQL Flexible Server."
  type        = bool
  default     = false
}

variable "postgres_ha_mode" {
  description = "High availability mode for PostgreSQL Flexible Server. Options are 'Disabled', 'ZoneRedundant', or 'SameZone'."
  type        = string
  default     = "Disabled"
}

variable "postgres_standby_availability_zone" {
  description = "The availability zone for the standby server in a high availability configuration. Required if ha_mode is 'ZoneRedundant' or 'SameZone'."
  type        = string
  default     = null
}

variable "postgres_databases" {
  description = "A list of databases to be created in the Aurora cluster"
  type        = list(string)
  default     = []
}

variable "postgres_extensions" {
  description = "A list of PostgreSQL extensions to allow-list on the Azure server."
  type        = list(string)
  default     = []
}

# AGIC
variable "agic_appgw_sku_name" {
  description = "The SKU name of the Application Gateway"
  type        = string
  default     = "Standard_v2"
  validation {
    condition = contains([
      "Standard_Small", "Standard_Medium", "Standard_Large",
      "Standard_v2", "WAF_Medium", "WAF_Large", "WAF_v2"
    ], var.agic_appgw_sku_name)
    error_message = "SKU name must be a valid Application Gateway SKU."
  }
}

variable "agic_appgw_sku_tier" {
  description = "The SKU tier of the Application Gateway"
  type        = string
  default     = "Standard_v2"
  validation {
    condition = contains([
      "Standard", "Standard_v2", "WAF", "WAF_v2"
    ], var.agic_appgw_sku_tier)
    error_message = "SKU tier must be a valid Application Gateway tier."
  }
}

variable "agic_appgw_capacity" {
  description = "The capacity (instance count) of the Application Gateway"
  type        = number
  default     = 2
}

variable "agic_enable_autoscaling" {
  description = "Enable autoscaling for Application Gateway"
  type        = bool
  default     = false
}

variable "agic_appgw_min_capacity" {
  description = "Minimum capacity for autoscaling"
  type        = number
  default     = 2
}

variable "agic_appgw_max_capacity" {
  description = "Maximum capacity for autoscaling"
  type        = number
  default     = 10
}

variable "agic_appgw_private_ip_address_allocation" {
  description = "The allocation method for the private IP address"
  type        = string
  default     = "Static"
  validation {
    condition     = contains(["Dynamic", "Static"], var.agic_appgw_private_ip_address_allocation)
    error_message = "Private IP address allocation must be either 'Dynamic' or 'Static'."
  }
}

variable "agic_appgw_request_routing_rule_type" {
  description = "The type of the request routing rule"
  type        = string
  default     = "Basic"
  validation {
    condition     = contains(["Basic", "PathBasedRouting"], var.agic_appgw_request_routing_rule_type)
    error_message = "Request routing rule type must be either 'Basic' or 'PathBasedRouting'."
  }
}

variable "agic_appgw_request_routing_rule_priority" {
  description = "The priority of the request routing rule"
  type        = number
  default     = 10
}

# Frontend Ports
variable "agic_appgw_frontend_port" {
  description = "Frontend port for the Application Gateway."
  type        = number
}

variable "agic_appgw_frontend_port_name" {
  description = "Name for the Application Gateway frontend port."
  type        = string
}

variable "agic_appgw_backend_pool_name" {
  description = "The name of the backend pool"
  type        = string
  default     = "backend-pool"
}

variable "agic_appgw_backend_port" {
  description = "Backend port for Application Gateway"
  type        = number
  default     = 80
}

variable "agic_appgw_backend_http_settings_name" {
  description = "The name of the backend HTTP settings"
  type        = string
  default     = "backend-http-settings"
}

variable "agic_appgw_cookie_based_affinity" {
  description = "Enable cookie based affinity"
  type        = string
  default     = "Disabled"
  validation {
    condition     = contains(["Enabled", "Disabled"], var.agic_appgw_cookie_based_affinity)
    error_message = "Cookie based affinity must be either 'Enabled' or 'Disabled'."
  }
}

variable "agic_appgw_protocol" {
  description = "The protocol for the Application Gateway"
  type        = string
  default     = "Http"
  validation {
    condition     = contains(["Http", "Https"], var.agic_appgw_protocol)
    error_message = "Protocol must be either 'Http' or 'Https'."
  }
}

variable "agic_appgw_request_timeout" {
  description = "The request timeout in seconds"
  type        = number
  default     = 30
}

# AKS CLUSTER CONFIGURATION
variable "aks_clusters" {
  description = "List of AKS clusters to deploy with node pool configs"
  type = list(object({
    # kubernetes_version            = string
    name                          = string
    avm_address_space             = optional(string, null)
    agic_address_space            = optional(string, null)
    private_cluster_enabled       = optional(bool, false)
    system_node_pool_vm_size      = string
    system_node_pool_count        = number
    system_node_pool_os_disk_size = number
    availability_zones            = optional(list(string), null)
    aks_enable_rbac               = optional(bool, false)
    aks_rbac_entra_group_ids      = optional(list(string), null)
    # User Node Pools
    user_node_pools = map(object({
      vm_size              = string
      node_count           = number
      min_count            = number
      max_count            = number
      os_disk_gb           = number
      os_disk_type         = optional(string, "Managed")
      labels               = optional(map(string), {})
      tags                 = optional(map(string), {})
      taints               = optional(list(string), [])
      auto_scaling_enabled = optional(bool, true)
      availability_zones   = optional(list(string), null)
      subnet_override      = optional(string, null)
      drain_timeout        = optional(number, 0)
      node_soak_duration   = optional(number, 0)
      max_surge            = optional(string, "10%")
    }))
    # Workload Identities
    workload_identities = list(object({
      name = string
      subjects = list(object({
        name       = string
        definition = string
      }))
    }))
    # Role assignments
    role_assignments = optional(list(object({
      name                  = string
      role                  = string
      scope                 = string
      principal             = optional(string, null)
      external_principal_id = optional(string, null)
      workload_name         = optional(string, null)
    })), []) # Default to empty list if not provided
  }))
  validation {
    condition = alltrue([
      for cluster in var.aks_clusters :
      length(cluster.name) <= 40
    ])
    error_message = "Cluster names must be 40 characters or less."
  }
}

# MONITORING & LOGGING
variable "aks_enable_monitoring" {
  description = "Enable Log Analytics workspace for AKS monitoring"
  type        = bool
  default     = true
}

variable "aks_log_retention_days" {
  description = "Log retention period in days"
  type        = number
  default     = 30

  validation {
    condition     = contains([7, 30, 60, 90, 120, 180, 270, 365, 550, 730], var.aks_log_retention_days)
    error_message = "Log retention must be one of: 7, 30, 60, 90, 120, 180, 270, 365, 550, 730 days."
  }
}

# NETWORKING CONFIGURATION
variable "aks_net_profile_service_cidr" {
  description = "CIDR for AKS service IPs"
  type        = string
  default     = "172.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.aks_net_profile_service_cidr, 0))
    error_message = "Service CIDR must be a valid CIDR block."
  }
}

variable "aks_net_profile_pod_cidr" {
  description = "CIDR for AKS pod IPs (used with overlay network)"
  type        = string
  default     = "10.244.0.0/16"
}

variable "aks_net_profile_dns_service_ip" {
  description = "DNS Service IP (must be within service CIDR)"
  type        = string
  default     = "172.20.0.10"

  validation {
    condition     = can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", var.aks_net_profile_dns_service_ip))
    error_message = "DNS service IP must be a valid IPv4 address."
  }
}

variable "waf_policies" {
  description = "List of WAF policies to create."
  type = list(object({
    name              = string
    allowed_ips       = optional(list(string), [])
    allowed_countries = optional(list(string), [])
  }))
  default = []
}

