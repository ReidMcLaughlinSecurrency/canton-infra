locals {
  name = var.name

  access_type = var.container_access_type

  metadata = var.metadata

  sa_id = var.storage_account_id

  resource_id = azurerm_storage_container.sc.id

  resource_name = azurerm_storage_container.sc.name
}
