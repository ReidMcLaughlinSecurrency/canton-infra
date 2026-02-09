locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  name = var.name

  tags = merge(var.tags, { Name = local.name })

  kv_id = azurerm_key_vault.kv.id

  kv_name = azurerm_key_vault.kv.name
}
