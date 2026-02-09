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

variable "name" {
  type        = string
  description = "Gateway Name"
}

variable "subnet_id" {
  type        = string
  description = "Subnet Id"
}

variable "subnet_ip" {
  type        = string
  description = "Subnet Ip"
}

variable "subnet_name" {
  type        = string
  description = "Subnet Name"
}

variable "sku_name" {
  description = "The SKU name of the Application Gateway"
  type        = string
  default     = "Standard_v2"
  validation {
    condition = contains([
      "Standard_Small", "Standard_Medium", "Standard_Large",
      "Standard_v2", "WAF_Medium", "WAF_Large", "WAF_v2"
    ], var.sku_name)
    error_message = "SKU name must be a valid Application Gateway SKU."
  }
}

variable "sku_tier" {
  description = "The SKU tier of the Application Gateway"
  type        = string
  default     = "Standard_v2"
  validation {
    condition = contains([
      "Standard", "Standard_v2", "WAF", "WAF_v2"
    ], var.sku_tier)
    error_message = "SKU tier must be a valid Application Gateway tier."
  }
}

variable "capacity" {
  description = "The capacity (instance count) of the Application Gateway"
  type        = number
  default     = 2
}

variable "enable_autoscaling" {
  description = "Enable autoscaling for Application Gateway"
  type        = bool
  default     = false
}

variable "min_capacity" {
  description = "Minimum capacity for autoscaling"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum capacity for autoscaling"
  type        = number
  default     = 10
}

variable "private_ip_address_allocation" {
  description = "The allocation method for the private IP address"
  type        = string
  default     = "Static"
  validation {
    condition     = contains(["Dynamic", "Static"], var.private_ip_address_allocation)
    error_message = "Private IP address allocation must be either 'Dynamic' or 'Static'."
  }
}

variable "request_routing_rule_type" {
  description = "The type of the request routing rule"
  type        = string
  default     = "Basic"
  validation {
    condition     = contains(["Basic", "PathBasedRouting"], var.request_routing_rule_type)
    error_message = "Request routing rule type must be either 'Basic' or 'PathBasedRouting'."
  }
}

variable "request_routing_rule_priority" {
  description = "The priority of the request routing rule"
  type        = number
  default     = 10
}

# Frontend Ports
variable "frontend_port" {
  description = "Frontend port for the Application Gateway."
  type        = number
}

variable "frontend_port_name" {
  description = "Name for the Application Gateway frontend port."
  type        = string
}

variable "backend_pool_name" {
  description = "The name of the backend pool"
  type        = string
  default     = "backend-pool"
}

variable "backend_port" {
  description = "Backend port for Application Gateway"
  type        = number
  default     = 80
}

variable "backend_http_settings_name" {
  description = "The name of the backend HTTP settings"
  type        = string
  default     = "backend-http-settings"
}

variable "cookie_based_affinity" {
  description = "Enable cookie based affinity"
  type        = string
  default     = "Disabled"
  validation {
    condition     = contains(["Enabled", "Disabled"], var.cookie_based_affinity)
    error_message = "Cookie based affinity must be either 'Enabled' or 'Disabled'."
  }
}

variable "protocol" {
  description = "The protocol for the Application Gateway"
  type        = string
  default     = "Http"
  validation {
    condition     = contains(["Http", "Https"], var.protocol)
    error_message = "Protocol must be either 'Http' or 'Https'."
  }
}

variable "request_timeout" {
  description = "The request timeout in seconds"
  type        = number
  default     = 30
}

variable "waf_policy_id" {
  description = "WAF policy ID"
  type        = string
  default     = null
}
