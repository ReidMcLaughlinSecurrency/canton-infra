# data source for existing storage account
data "azurerm_storage_account" "fetch" {
  name                = local.name
  resource_group_name = local.rg_name
}
