locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  kv_id = var.id

  tags = merge(var.tags)

  secrets = var.secrets

  secret_names = nonsensitive(keys(local.secrets))

  seeded = [for seed in azurerm_key_vault_secret.seed : seed.name]
}
