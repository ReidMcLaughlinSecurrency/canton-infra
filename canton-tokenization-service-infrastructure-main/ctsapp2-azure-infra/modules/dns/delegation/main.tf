# Data source to reference existing hub DNS zone (xx.com)
data "azurerm_dns_zone" "parent_zone" {
  name                = local.parent_zone_name
  resource_group_name = local.parent_zone_rg_name
}

# Create NS Records in Root Zone for Delegation
resource "azurerm_dns_ns_record" "parent_zone_delegation" {
  name                = local.zone_short_name # e.g., "signoz", "argocd", "jpmc" (domain label)
  ttl                 = 300
  zone_name           = data.azurerm_dns_zone.parent_zone.name                # parent zone name (e.g., xx.com)
  resource_group_name = data.azurerm_dns_zone.parent_zone.resource_group_name # hub DNS RG
  records             = local.name_servers                                  # from the created domain zone
  tags                = local.tags
  depends_on          = [data.azurerm_dns_zone.parent_zone]
}
