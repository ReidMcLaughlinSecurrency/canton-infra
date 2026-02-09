# Storage - Create new Storage Account if it is enabled
resource "azurerm_storage_account" "sa" {
  resource_group_name              = local.rg_name
  location                         = local.rg_location
  name                             = local.name
  account_tier                     = local.account_tier
  account_replication_type         = local.account_replication_type
  cross_tenant_replication_enabled = local.cross_tenant_replication_enabled
  tags                             = local.tags
}
