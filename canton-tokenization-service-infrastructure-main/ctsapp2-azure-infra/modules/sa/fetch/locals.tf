locals {
  rg_name = var.rg_name

  name = var.name

  output_name = data.azurerm_storage_account.fetch.name

  output_id = data.azurerm_storage_account.fetch.id
}
