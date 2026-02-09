locals {
  rg_name = var.rg_name

  name = var.name

  secrets = toset(var.secrets)

  kv_id = data.azurerm_key_vault.kv.id

  output_secrets = { for k in local.secrets : k => data.azurerm_key_vault_secret.secrets[k].value }
}
