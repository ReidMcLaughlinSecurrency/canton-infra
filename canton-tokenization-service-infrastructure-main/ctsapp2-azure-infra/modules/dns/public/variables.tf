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

variable "zone_name" {
  description = "public DNS domains to create"
  type        = string # the public DNS zone to create // root domain like xx.com
}
