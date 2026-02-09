# Data sources for existing private DNS zones
data "azurerm_private_dns_zone" "private_zones" {
  for_each            = { for z in local.private_zone_links : z.name => z }
  name                = each.value.zone_name
  resource_group_name = each.value.rg_name
}

# Link private DNS zones to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "private_zone_vnet_links" {
  for_each              = { for z in local.private_zone_links : z.name => z }
  name                  = "${each.key}-vnet-link"
  virtual_network_id    = local.vnet_id
  private_dns_zone_name = data.azurerm_private_dns_zone.private_zones[each.value.name].name                # private zone name (e.g., xx.com) in Hub
  resource_group_name   = data.azurerm_private_dns_zone.private_zones[each.value.name].resource_group_name # private DNS RG in the Hub
  registration_enabled  = each.value.registration_enabled
  tags                  = each.value.tags
  depends_on            = [data.azurerm_private_dns_zone.private_zones]
}

