# Sync to current Key Vault
resource "azurerm_key_vault_secret" "seed" {
  for_each     = { for k in local.secret_names : k => k }
  name         = each.key
  value        = local.secrets[each.key]
  key_vault_id = local.kv_id
}
