# Blob Container
resource "azurerm_storage_container" "sc" {
  name                  = local.name
  storage_account_id    = local.sa_id
  container_access_type = local.access_type
  metadata              = local.metadata
}
