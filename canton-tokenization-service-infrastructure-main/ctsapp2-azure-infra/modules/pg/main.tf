# Random Password Secrets
resource "random_password" "generate_pwd" {
  length           = 20
  special          = false
  override_special = "!<)%*}#(]{>:?$&["
}

# Generate random passwords for app users (one per database)
resource "random_password" "app_user_password" {
  for_each         = local.databases_set
  length           = 20
  special          = false
  override_special = "!<)%*}#(]{>:?$&["
}

# Postgres server Creds
resource "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "${local.name}-db-pwd"
  value        = random_password.generate_pwd.result
  key_vault_id = local.kv_id
  depends_on   = [random_password.generate_pwd]
}

# Azure PostgreSQL Flexible Server (Private network)
resource "azurerm_postgresql_flexible_server" "postgres" {
  name                   = local.name
  resource_group_name    = local.rg_name
  location               = local.rg_location
  administrator_login    = local.admin_username
  administrator_password = azurerm_key_vault_secret.postgres_admin_password.value
  version                = local.pg_version
  storage_mb             = local.storage_mb
  sku_name               = local.sku_name
  zone                   = local.zone
  delegated_subnet_id    = local.delegated_subnet_id
  private_dns_zone_id    = local.private_domain_id
  high_availability {
    mode                      = local.ha_mode
    standby_availability_zone = local.standby_availability_zone
  }
  public_network_access_enabled = local.public_network_access_enabled
  tags = merge(
    local.tags,
    {
      Name = local.name
    }
  )
  depends_on = [azurerm_key_vault_secret.postgres_admin_password]
}

resource "azurerm_postgresql_flexible_server_configuration" "postgres_extensions" {
  count      = length(local.extensions) > 0 ? 1 : 0
  name       = "azure.extensions"
  server_id  = azurerm_postgresql_flexible_server.postgres.id
  value      = join(",", local.extensions)
  depends_on = [azurerm_postgresql_flexible_server.postgres]
}

# Store app user credentials in Key Vault
resource "azurerm_key_vault_secret" "app_secret" {
  for_each = local.databases_set
  name     = "app-${each.key}-db-credentials"
  value = jsonencode({
    db_server                      = local.postgres_name
    db_username                    = "${each.key}_user"
    db_schema                      = "${each.key}_user"
    db_user_password               = random_password.app_user_password[each.key].result
    db_hostname                    = local.postgres_connection.db_fqdn
    db_port                        = local.postgres_connection.db_port
    dbname                         = each.key
    db_name                        = each.key
    db_connection_string           = "postgresql://${each.key}_user:${random_password.app_user_password[each.key].result}@${local.postgres_connection.db_fqdn}:${local.postgres_connection.db_port}/${each.key}?schema=${each.key}_user&sslmode=require"
    db_connection_string_wo_schema = "postgresql://${each.key}_user:${random_password.app_user_password[each.key].result}@${local.postgres_connection.db_fqdn}:${local.postgres_connection.db_port}/${each.key}?sslmode=require"
  })
  key_vault_id = local.kv_id
  depends_on   = [random_password.app_user_password, azurerm_postgresql_flexible_server.postgres]
}

# resource "time_sleep" "wait_for_kv_rbac" {
#   depends_on = [azurerm_role_assignment.kv_role_assignment]
#   create_duration = "300s"  # wait 5 minutes
# }

# Store master credentials in Key Vault
resource "azurerm_key_vault_secret" "postgres_master_credentials" {
  name         = "${local.name}-master-creds"
  value        = local.updated_master_secret_string
  key_vault_id = local.kv_id
  depends_on   = [azurerm_postgresql_flexible_server.postgres]
}

# TODO - do we need to create cname for postgres?
resource "azurerm_private_dns_cname_record" "custom_postgres_cname" {
  name                = "${local.name}-db"
  zone_name           = local.private_domain_name
  resource_group_name = local.rg_name
  ttl                 = 300
  record              = azurerm_postgresql_flexible_server.postgres.fqdn
  depends_on          = [azurerm_postgresql_flexible_server.postgres]
}
