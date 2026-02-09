module "azure_rg" {
  providers       = { azurerm = azurerm.spoke }
  source          = "./modules/rg"
  tags            = local.tags
  name            = local.rg_name
  location        = var.location
  network_watcher = var.rg_network_watcher
}

module "azure_vnet_external" {
  providers  = { azurerm = azurerm.spoke }
  count      = local.vnet_external
  source     = "./modules/vnet/external"
  name       = local.vnet_external_name
  rg_name    = local.vnet_external_rg_name
  depends_on = [module.azure_rg]
}

module "azure_vnet_make" {
  providers        = { azurerm = azurerm.spoke }
  count            = local.vnet_create
  source           = "./modules/vnet/make"
  rg_name          = module.azure_rg.name
  rg_id            = module.azure_rg.id
  rg_location      = module.azure_rg.location
  tags             = local.tags
  name             = local.vnet_name
  address_space    = local.vnet_address_space
  enable_telemetry = var.vnet_enable_telemetry
  subnets          = local.vnet_subnets
  depends_on       = [module.azure_rg]
}

# INFO: Peering blocks to provider type repeated due to non dynamic provider selection
module "azure_vnet_peering_telemetry" {
  providers  = { azurerm = azurerm.telemetry }
  for_each   = { for peer in local.vnet_peerings : peer.vnet_name => peer if peer.hub == "telemetry" }
  source     = "./modules/vnet/peer"
  rg_name    = each.value.rg_name
  id         = each.value.vnet_id
  name       = each.value.vnet_name
  peer_id    = local.vnet_spoke_id
  peer_name  = local.vnet_spoke_name
  depends_on = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external]
}

# INFO: Peering blocks to provider type repeated due to non dynamic provider selection
module "azure_vnet_peering_deployer" {
  providers  = { azurerm = azurerm.deployer }
  for_each   = { for peer in local.vnet_peerings : peer.vnet_name => peer if peer.hub == "deployer" }
  source     = "./modules/vnet/peer"
  rg_name    = each.value.rg_name
  id         = each.value.vnet_id
  name       = each.value.vnet_name
  peer_id    = local.vnet_spoke_id
  peer_name  = local.vnet_spoke_name
  depends_on = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external]
}

module "azure_vnet_peering_spoke" {
  providers  = { azurerm = azurerm.spoke }
  for_each   = { for peer in local.vnet_peerings : peer.vnet_name => peer }
  source     = "./modules/vnet/peer"
  rg_name    = local.vnet_spoke_rg_name
  id         = local.vnet_spoke_id
  name       = local.vnet_spoke_name
  peer_id    = each.value.vnet_id
  peer_name  = each.value.vnet_name
  depends_on = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external]
}

module "azure_storage_account_fetch" {
  providers  = { azurerm = azurerm.storage }
  count      = local.sa_external
  source     = "./modules/sa/fetch"
  name       = local.sa_external_name
  rg_name    = local.sa_external_rg_name
  depends_on = [module.azure_rg]
}

module "azure_storage_account_make" {
  providers                        = { azurerm = azurerm.spoke }
  source                           = "./modules/sa/account"
  count                            = local.storage_create
  rg_name                          = module.azure_rg.name
  rg_id                            = module.azure_rg.id
  rg_location                      = module.azure_rg.location
  tags                             = local.tags
  name                             = local.sa_name
  account_tier                     = var.storage_account_tier
  account_replication_type         = var.storage_account_replication_type
  cross_tenant_replication_enabled = var.storage_cross_tenant_replication_enabled
  depends_on                       = [module.azure_rg]
}

module "azure_storage_container_make" {
  providers             = { azurerm = azurerm.spoke }
  source                = "./modules/sa/container"
  for_each              = local.storage_containers
  name                  = each.value.name
  storage_account_id    = local.sa_id
  container_access_type = each.value.container_access_type
  metadata              = each.value.metadata
  depends_on            = [module.azure_storage_account_make, module.azure_storage_account_fetch]
}

module "azure_kv_make" {
  providers   = { azurerm = azurerm.spoke }
  source      = "./modules/kv/make"
  count       = local.kv_create
  rg_name     = module.azure_rg.name
  rg_id       = module.azure_rg.id
  rg_location = module.azure_rg.location
  tags        = local.tags
  name        = local.kv_name
  depends_on  = [module.azure_rg]
}

module "azure_kv_fetch" {
  providers  = { azurerm = azurerm.vault }
  source     = "./modules/kv/fetch"
  count      = local.kv_fetch
  name       = local.kv_source_name
  rg_name    = local.kv_source_rg_name
  secrets    = local.kv_source_secret_names
  depends_on = [module.azure_rg, module.azure_kv_make]
}

module "azure_kv_seed" {
  providers   = { azurerm = azurerm.spoke }
  source      = "./modules/kv/seed"
  count       = local.kv_seed
  rg_name     = module.azure_rg.name
  rg_id       = module.azure_rg.id
  rg_location = module.azure_rg.location
  tags        = local.tags
  id          = local.kv_id
  secrets     = local.kv_seed_secrets
  depends_on  = [module.azure_rg, module.azure_kv_make, module.azure_kv_fetch]
}

module "azure_dns_public" {
  providers   = { azurerm = azurerm.spoke }
  source      = "./modules/dns/public"
  for_each    = { for zone in local.dns_public_zones : zone.name => zone }
  rg_name     = module.azure_rg.name
  rg_id       = module.azure_rg.id
  rg_location = module.azure_rg.location
  tags        = local.tags
  zone_name   = each.value.zone_name
  depends_on  = [module.azure_rg]
}

module "azure_dns_public_delegation" {
  providers           = { azurerm = azurerm.dns }
  source              = "./modules/dns/delegation"
  for_each            = { for zone in local.dns_public_zones : zone.name => zone if zone.parent_zone_rg_name != null && zone.parent_zone_rg_name != "" }
  rg_name             = module.azure_rg.name
  rg_id               = module.azure_rg.id
  rg_location         = module.azure_rg.location
  tags                = local.tags
  zone_short_name     = each.value.name
  parent_zone_name    = each.value.parent_zone_name
  parent_zone_rg_name = each.value.parent_zone_rg_name
  name_servers        = module.azure_dns_public[each.value.name].name_servers
  depends_on          = [module.azure_rg, module.azure_dns_public]
}

module "azure_dns_private" {
  providers   = { azurerm = azurerm.spoke }
  for_each    = { for zone in local.dns_private_zones : zone.name => zone }
  source      = "./modules/dns/private"
  rg_name     = module.azure_rg.name
  rg_id       = module.azure_rg.id
  rg_location = module.azure_rg.location
  tags        = local.tags
  zone_name   = each.value.zone_name
  depends_on  = [module.azure_rg]
}

module "azure_dns_private_dns_vnet_links" {
  providers     = { azurerm = azurerm.spoke }
  source        = "./modules/dns/link"
  rg_name       = module.azure_rg.name
  rg_id         = module.azure_rg.id
  rg_location   = module.azure_rg.location
  tags          = local.tags
  vnet_id       = local.vnet_spoke_id
  vnet_name     = local.vnet_spoke_name
  private_zones = local.dns_private_zones
  depends_on    = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external, module.azure_dns_private]
}

module "azure_dns_telemetry_hub_private_dns_vnet_links" {
  providers     = { azurerm = azurerm.telemetry }
  source        = "./modules/dns/link"
  rg_name       = module.azure_rg.name
  rg_id         = module.azure_rg.id
  rg_location   = module.azure_rg.location
  tags          = local.tags
  vnet_id       = local.vnet_spoke_id
  vnet_name     = local.vnet_spoke_name
  private_zones = [for pv in local.dns_hub_private_zones : pv if pv.hub == "telemetry"]
  depends_on    = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external]
}

module "azure_dns_deployer_hub_private_dns_vnet_links" {
  providers     = { azurerm = azurerm.deployer }
  source        = "./modules/dns/link"
  rg_name       = module.azure_rg.name
  rg_id         = module.azure_rg.id
  rg_location   = module.azure_rg.location
  tags          = local.tags
  vnet_id       = local.vnet_spoke_id
  vnet_name     = local.vnet_spoke_name
  private_zones = [for pv in local.dns_hub_private_zones : pv if pv.hub == "deployer"]
  depends_on    = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external]
}

module "azure_postgres" {
  providers                     = { azurerm = azurerm.spoke }
  source                        = "./modules/pg"
  count                         = local.postgres_create ? 1 : 0
  rg_name                       = module.azure_rg.name
  rg_id                         = module.azure_rg.id
  rg_location                   = module.azure_rg.location
  tags                          = local.tags
  name                          = local.pg_name
  admin_username                = var.postgres_admin_username
  pg_version                    = var.postgres_version
  storage_mb                    = var.postgres_storage_mb
  sku_name                      = var.postgres_sku_name
  zone                          = var.postgres_zone
  public_network_access_enabled = var.postgres_public_network_access_enabled
  ha_mode                       = var.postgres_ha_mode
  standby_availability_zone     = var.postgres_standby_availability_zone
  databases                     = var.postgres_databases
  extensions                    = var.postgres_extensions
  kv_id                         = local.kv_id
  private_domain_id             = module.azure_dns_private[local.private_postgres_zone_name].id
  private_domain_name           = module.azure_dns_private[local.private_postgres_zone_name].name
  delegated_subnet_id           = local.delegated_subnet_id
  depends_on                    = [module.azure_rg, module.azure_kv_make, module.azure_vnet_make, module.azure_vnet_external, module.azure_dns_private]
}

module "azure_waf" {
  providers         = { azurerm = azurerm.spoke }
  source            = "./modules/waf"
  for_each          = { for waf in local.waf_policies : waf.name => waf }
  name              = "${local.prefix}-${each.value.name}-${local.environment}-waf"
  rg_name           = module.azure_rg.name
  rg_location       = module.azure_rg.location
  tags              = local.tags
  allowed_ips       = each.value.allowed_ips
  allowed_countries = each.value.allowed_countries
  depends_on        = [module.azure_rg]
}

module "azure_agic" {
  providers                     = { azurerm = azurerm.spoke }
  source                        = "./modules/agic"
  for_each                      = { for cluster in local.clusters : cluster.agic_gateway_name => cluster }
  rg_name                       = module.azure_rg.name
  rg_id                         = module.azure_rg.id
  rg_location                   = module.azure_rg.location
  tags                          = local.tags
  name                          = each.value.agic_gateway_name
  subnet_id                     = local.subnets_by_name[each.value.agic_subnet_name].id
  subnet_ip                     = cidrhost(local.subnets_by_name[each.value.agic_subnet_name].address_prefixes[0], 10)
  subnet_name                   = each.value.agic_subnet_name
  sku_name                      = var.agic_appgw_sku_name
  sku_tier                      = var.agic_appgw_sku_tier
  capacity                      = var.agic_appgw_capacity
  enable_autoscaling            = var.agic_enable_autoscaling
  min_capacity                  = var.agic_appgw_min_capacity
  max_capacity                  = var.agic_appgw_max_capacity
  private_ip_address_allocation = var.agic_appgw_private_ip_address_allocation
  request_routing_rule_type     = var.agic_appgw_request_routing_rule_type
  request_routing_rule_priority = var.agic_appgw_request_routing_rule_priority
  frontend_port                 = var.agic_appgw_frontend_port
  frontend_port_name            = var.agic_appgw_frontend_port_name
  backend_pool_name             = var.agic_appgw_backend_pool_name
  backend_port                  = var.agic_appgw_backend_port
  backend_http_settings_name    = var.agic_appgw_backend_http_settings_name
  cookie_based_affinity         = var.agic_appgw_cookie_based_affinity
  protocol                      = var.agic_appgw_protocol
  waf_policy_id                 = local.waf_policy_id
  depends_on                    = [module.azure_rg, module.azure_vnet_make, module.azure_vnet_external, module.azure_dns_public]
}

module "azure_aks" {
  providers = { azurerm = azurerm.spoke }
  source    = "./modules/aks"
  for_each  = { for cluster in local.clusters : cluster.name => cluster }
  cluster = merge({}, each.value, {
    avm_subnet_id : local.subnets_by_name[each.value.avm_subnet_name].id,
    agic_subnet_id : local.subnets_by_name[each.value.agic_subnet_name].id,
    application_gateway_id : module.azure_agic[each.value.agic_gateway_name].id
  })
  workload_identities        = each.value.workload_identities
  role_assignments           = each.value.role_assignments
  prefix                     = local.prefix
  rg_name                    = module.azure_rg.name
  rg_id                      = module.azure_rg.id
  rg_location                = module.azure_rg.location
  tags                       = local.tags
  monitoring_name            = local.cluster_monitoring_name
  enable_monitoring          = var.aks_enable_monitoring
  log_retention_days         = var.aks_log_retention_days
  net_profile_service_cidr   = var.aks_net_profile_service_cidr
  net_profile_pod_cidr       = var.aks_net_profile_pod_cidr
  net_profile_dns_service_ip = var.aks_net_profile_dns_service_ip
  kv_id                      = local.kv_id
  sa_id                      = local.sa_id
  private_dns_list           = [for k, v in module.azure_dns_private : { name = k, id = v.id }]
  public_dns_list            = [for k, v in module.azure_dns_public : { name = k, id = v.id }]
  depends_on                 = [module.azure_rg, module.azure_kv_make, module.azure_vnet_make, module.azure_vnet_external, module.azure_dns_public, module.azure_dns_private, module.azure_agic]
}
