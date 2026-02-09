locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  tags = merge(var.tags, { Name = var.name })

  name = var.name

  kv_id = var.kv_id

  admin_username = var.admin_username

  pg_version = var.pg_version

  storage_mb = var.storage_mb

  sku_name = var.sku_name

  zone = var.zone

  delegated_subnet_id = var.delegated_subnet_id

  ha_mode = var.ha_mode

  standby_availability_zone = var.standby_availability_zone

  public_network_access_enabled = var.public_network_access_enabled

  extensions = var.extensions

  private_domain_id = var.private_domain_id

  private_domain_name = var.private_domain_name

  databases_set = toset(var.databases)

  postgres_connection = {
    db_fqdn = azurerm_postgresql_flexible_server.postgres.fqdn
    db_port = 5432
  }

  existing_master_secret = {
    db_username      = azurerm_postgresql_flexible_server.postgres.administrator_login
    db_user_password = azurerm_postgresql_flexible_server.postgres.administrator_password
  }

  connection_details = {
    db_hostname = azurerm_postgresql_flexible_server.postgres.fqdn
    db_port     = 5432
  }

  updated_master_secret_string = jsonencode(merge(
    local.existing_master_secret,
    local.connection_details
  ))

  postgres_name = azurerm_postgresql_flexible_server.postgres.name

  postgres_id = azurerm_postgresql_flexible_server.postgres.id

  postgres_fqdn = azurerm_postgresql_flexible_server.postgres.fqdn
}
