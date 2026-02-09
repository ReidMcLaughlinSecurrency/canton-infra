locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  zone_short_name = var.zone_short_name

  parent_zone_name = var.parent_zone_name

  parent_zone_rg_name = var.parent_zone_rg_name

  name_servers = var.name_servers

  tags = merge(var.tags, {
    Name = local.zone_short_name
  })

  output_delegation_id = azurerm_dns_ns_record.parent_zone_delegation.id

  output_delegation_name = azurerm_dns_ns_record.parent_zone_delegation.name

  output_delegation_fqdn = azurerm_dns_ns_record.parent_zone_delegation.fqdn
}
