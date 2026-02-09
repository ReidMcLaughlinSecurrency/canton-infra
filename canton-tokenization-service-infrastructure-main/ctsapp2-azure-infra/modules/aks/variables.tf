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

variable "kv_id" {
  type        = string
  description = "key vault id"
}

variable "sa_id" {
  type        = string
  description = "storage account id"
}

variable "prefix" {
  type        = string
  description = "cluster prefix"
}

variable "monitoring_name" {
  description = "Name of the cluster monitoring to be created or referenced."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.monitoring_name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "cluster" {
  description = "AKS cluster to deploy with node pool configs"
  type = object({
    # kubernetes_version            = string
    name                          = string
    avm_subnet_id                 = string
    agic_subnet_id                = string
    application_gateway_id        = string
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
  })
  validation {
    condition     = length(var.cluster.name) <= 40
    error_message = "Cluster names must be 40 characters or less."
  }
}

variable "workload_identities" {
  description = "AKS cluster Role Assignments"
  type = list(object({
    name = string
    subjects = list(object({
      name       = string
      definition = string
    }))
  }))
}

variable "role_assignments" {
  description = "AKS cluster Role Assignments"
  type = list(object({
    name                  = string
    role                  = string
    scope                 = string
    principal             = optional(string, null)
    workload_name         = optional(string, null)
    external_principal_id = optional(string, null)
  }))
}

# MONITORING & LOGGING
variable "enable_monitoring" {
  description = "Enable Log Analytics workspace for AKS monitoring"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Log retention period in days"
  type        = number
  default     = 30

  validation {
    condition     = contains([7, 30, 60, 90, 120, 180, 270, 365, 550, 730], var.log_retention_days)
    error_message = "Log retention must be one of: 7, 30, 60, 90, 120, 180, 270, 365, 550, 730 days."
  }
}

# NETWORKING CONFIGURATION
variable "net_profile_service_cidr" {
  description = "CIDR for AKS service IPs"
  type        = string
  default     = "172.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.net_profile_service_cidr, 0))
    error_message = "Service CIDR must be a valid CIDR block."
  }
}

variable "net_profile_pod_cidr" {
  description = "CIDR for AKS pod IPs (used with overlay network)"
  type        = string
  default     = "10.244.0.0/16"
}

variable "net_profile_dns_service_ip" {
  description = "DNS Service IP (must be within service CIDR)"
  type        = string
  default     = "172.20.0.10"

  validation {
    condition     = can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", var.net_profile_dns_service_ip))
    error_message = "DNS service IP must be a valid IPv4 address."
  }
}

variable "private_dns_list" {
  type = list(object({
    name = string
    id   = string
  }))
  description = "List of Private DNS zones created"
}

variable "public_dns_list" {
  type = list(object({
    name = string
    id   = string
  }))
  description = "List of Public DNS zones created"
}
