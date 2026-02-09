locals {
  rg_name = var.rg_name

  name = var.name

  peer_id = var.peer_id

  peer_name = var.peer_name

  allow_virtual_network_access = var.allow_virtual_network_access

  allow_forwarded_traffic = var.allow_forwarded_traffic

  output_peer_id = azurerm_virtual_network_peering.current_to_peer.id

  output_peer_name = azurerm_virtual_network_peering.current_to_peer.name
}
