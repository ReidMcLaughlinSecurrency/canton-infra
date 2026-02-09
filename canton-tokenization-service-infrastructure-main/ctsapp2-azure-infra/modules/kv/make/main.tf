# Get current client configuration
data "azurerm_client_config" "current" {}

# KEY VAULT - Create new key vault if key_vault_name is null/empty
resource "azurerm_key_vault" "kv" {
  name                       = local.name
  location                   = local.rg_location
  resource_group_name        = local.rg_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  rbac_authorization_enabled = true
  tags                       = local.tags
}

resource "azurerm_role_assignment" "kv_role_assignment" {
  scope                = local.kv_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
  depends_on           = [azurerm_key_vault.kv]
}
