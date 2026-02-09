locals {
  rg_name = var.rg_name

  name = var.name

  output_name = data.azurerm_virtual_network.external.name

  output_id = data.azurerm_virtual_network.external.id

  output_subnets = [
    for subnet in data.azurerm_virtual_network.external.subnets : {
      id               = subnet.id
      name             = subnet.name
      address_prefixes = subnet.address_prefixes
    }
  ]
}
