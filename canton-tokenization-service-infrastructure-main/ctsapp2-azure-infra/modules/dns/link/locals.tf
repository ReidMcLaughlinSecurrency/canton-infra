locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  tags = merge(var.tags, {})

  vnet_id = var.vnet_id

  vnet_name = var.vnet_name

  private_zone_links = [
    for z in var.private_zones : {
      name                 = "${z.name}-${local.vnet_name}-vl"
      zone_name            = z.zone_name
      rg_name              = z.rg_name
      registration_enabled = z.registration_enabled
      tags                 = merge(local.tags, { Name = "${z.name}-${local.vnet_name}-vl" })
    }
  ]

  output_links = [for link in azurerm_private_dns_zone_virtual_network_link.private_zone_vnet_links : {
    id   = link.id,
    name = link.name,
  }]
}
