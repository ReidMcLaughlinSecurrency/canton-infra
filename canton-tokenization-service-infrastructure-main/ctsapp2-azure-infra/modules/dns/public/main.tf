# Create Public DNS Zones
resource "azurerm_dns_zone" "public_zone" {
  name                = local.zone_name
  resource_group_name = local.rg_name
  tags                = local.tags
}