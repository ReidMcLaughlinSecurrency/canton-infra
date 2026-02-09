# Create private DNS zones
resource "azurerm_private_dns_zone" "private_zone" {
  name                = local.zone_name
  resource_group_name = local.rg_name
  tags                = local.tags
}
