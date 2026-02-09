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

variable "zone_short_name" {
  description = "public DNS domain name"
  type        = string # the public DNS zone to create // root domain like xx.com
}

variable "name_servers" {
  description = "public DNS domain name servers added to root zone"
  type        = list(string)
}

variable "parent_zone_name" {
  description = "Parent Zone name for NS delegation"
  type        = string
}

variable "parent_zone_rg_name" {
  description = "Parent Zone rg name for NS delegation"
  type        = string
}

