locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  tags = merge(var.tags, { Name = var.name })

  name = var.name

  account_tier = var.account_tier

  account_replication_type = var.account_replication_type

  cross_tenant_replication_enabled = var.cross_tenant_replication_enabled

  resource_id = azurerm_storage_account.sa.id

  resource_name = azurerm_storage_account.sa.name
}
