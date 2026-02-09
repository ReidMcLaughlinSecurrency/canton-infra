locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location
  
  zone_name = var.zone_name

  tags = merge(var.tags, {
    Name = local.zone_name
  })

  output_zone_id = azurerm_private_dns_zone.private_zone.id

  output_zone_name = azurerm_private_dns_zone.private_zone.name
}
