locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  zone_name = var.zone_name

  tags = merge(var.tags, {
    Name = local.zone_name
  })

  output_zone_id = azurerm_dns_zone.public_zone.id

  output_zone_name = azurerm_dns_zone.public_zone.name

  output_name_servers = azurerm_dns_zone.public_zone.name_servers
}
