# Create peering from current VNet to all specified Peer VNets
resource "azurerm_virtual_network_peering" "current_to_peer" {
  name                         = "peer-${local.name}-to-${basename(local.peer_name)}"
  resource_group_name          = local.rg_name
  virtual_network_name         = local.name
  remote_virtual_network_id    = local.peer_id
  allow_virtual_network_access = local.allow_virtual_network_access
  allow_forwarded_traffic      = local.allow_forwarded_traffic
}
