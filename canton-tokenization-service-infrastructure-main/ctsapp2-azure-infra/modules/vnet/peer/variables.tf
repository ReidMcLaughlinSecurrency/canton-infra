variable "rg_name" {
  description = "Name of the resource group"
  type        = string
}

variable "id" {
  description = "Id of the virtual network."
  type        = string

}

variable "name" {
  description = "Name of the virtual network."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "The name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "peer_id" {
  description = "Id of the Peer virtual network."
  type        = string
}

variable "peer_name" {
  description = "Name of the Peer virtual network."
  type        = string
}

variable "allow_virtual_network_access" {
  description = "Specifies whether the peering allows access to the remote virtual network. Set to true to enable communication between VNets."
  type        = bool
  default     = true
}

variable "allow_forwarded_traffic" {
  description = "Specifies whether forwarded traffic from the remote virtual network is allowed. Set to true to enable transit routing scenarios."
  type        = bool
  default     = true
}
