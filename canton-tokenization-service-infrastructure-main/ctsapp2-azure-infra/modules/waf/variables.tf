variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "rg_location" {
  description = "Location of the resource group"
  type        = string
}

variable "tags" {
  description = "Base tags to apply to the WAF resources"
  type        = map(string)
}

variable "name" {
  description = "Name of the waf to be created or referenced. Used when provisioning a waf"
  type        = string
}

variable "allowed_ips" {
  type        = list(string)
  description = "List of allowed IPs"
  default     = []
}

variable "allowed_countries" {
  type        = list(string)
  description = "List of allowed countries"
  default     = []
}
