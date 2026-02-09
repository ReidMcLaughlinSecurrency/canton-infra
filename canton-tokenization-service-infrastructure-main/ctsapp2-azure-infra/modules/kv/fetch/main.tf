# Data source to get the Azure Key Vault
data "azurerm_key_vault" "kv" {
  name                = local.name
  resource_group_name = local.rg_name
}

# Data source to get secrets from Azure Key Vault
data "azurerm_key_vault_secret" "secrets" {
  for_each     = local.secrets
  name         = each.value
  key_vault_id = local.kv_id
}
