#####################################################################################################################
#              General Config
#####################################################################################################################
prefix       = "canton"
project_name = "controlplane" #controlplane/argocd/signoz/jpmc
environment  = "dev"          # dev/qa/uat/prod
location     = "eastus"
tags = {
  Owner      = "DTCC Team"
  CostCenter = "Engineering"
  Project    = "DEVX Azure Platform"
}
# hub_subscription_id   = "b21a57d9-fc2a-4f0b-b12b-3ba7286fa389" # Hub subscription_id
# spoke_subscription_id = "b21a57d9-fc2a-4f0b-b12b-3ba7286fa389" # Target subscription_id

#####################################################################################################################
#              VNet Config
################################################s#####################################################################
vnet_create     = false
vnet_cidr_block = "10.0.0.0/16"
# TODO can be removed later
# vnet_public_subnets       = ["10.0.130.0/24", "10.0.131.0/24"]
# vnet_private_subnets      = ["10.0.0.0/20", "10.0.16.0/24", "10.0.32.0/20", "10.0.48.0/24", "10.0.64.0/20"]
# vnet_agic_private_subnets = ["10.0.80.0/24", "10.0.81.0/24", "10.0.82.0/24"]
# vnet_database_subnets     = ["10.0.128.0/28", "10.0.128.16/28"]
vnet_enable_telemetry      = false
vnet_defaultOutboundAccess = true

#####################################################################################################################
#              Storage Config
#####################################################################################################################
storage_create                           = false
storage_cross_tenant_replication_enabled = true
storage_account_tier                     = "Standard"
storage_account_replication_type         = "LRS"

#####################################################################################################################
#              Key Vault Config
#####################################################################################################################
keyvault_create         = false
keyvault_source_name    = ""
keyvault_source_secrets = []

#####################################################################################################################
#              DNS Config
#####################################################################################################################
dns_public_zones = [
  # {
  #   name      = "hub"
  #   zone_name = "azx.launchpad.dtcc-da.com"
  # },
  # {
  #   name      = "argocd"
  #   zone_name = "argocd.azx.launchpad.dtcc-da.com" # "lcp-az-dev-argocd.azx.launchpad.dtcc-da.com"
  # }
]
// dns_hub_public_zone = null
dns_private_zones = [
  # {
  #   zone_name      = "signoz"
  #   parent_zone_name = "azx.launchpad.dtcc-da.internal" # "lcp-az-dev-signoz.azx.launchpad.dtcc-da.internal"
  # }
]
dns_hub_private_zones = []

#####################################################################################################################
#              PostgreSQL Config
#####################################################################################################################
postgres_create                        = false
postgres_admin_username                = "dbmasteruser"
postgres_version                       = "16"
postgres_storage_mb                    = 65536
postgres_zone                          = "1"
postgres_sku_name                      = "GP_Standard_D2s_v3"
postgres_public_network_access_enabled = false
postgres_ha_mode                       = "SameZone"
postgres_standby_availability_zone     = "1"

# App databases
postgres_databases = []

#####################################################################################################################
#              AKS Config
#####################################################################################################################
# TODO We have to verify with IEU - NETWORKING CONFIGURATION# Ensure these don't overlap with your VNet or other services
aks_net_profile_service_cidr   = "172.20.0.0/16" # Service cluster IP range
aks_net_profile_pod_cidr       = "10.244.0.0/16" # Pod IP range (for overlay mode)
aks_net_profile_dns_service_ip = "172.20.0.10"   # Must be within service CIDR

# MONITORING & COMPLIANCE
aks_enable_monitoring  = false # Enable Log Analytics for production
aks_log_retention_days = 30    # Options: 7, 30, 60, 90, 120, 180, 270, 365, 550, 730
aks_clusters           = []

#####################################################################################################################
#             VNET Peering
#####################################################################################################################

vnet_peerings = [
  # Primary hub
  # {
  #   vnet_id             = "/subscriptions/12345678-.../virtualNetworks/vnet-hub-eastus"
  #   rg_name = "rg-hub-global"
  #   vnet_name           = "vnet-hub-eastus"
  # },
  # # DR hub
  # {
  #   vnet_id             = "/subscriptions/12345678-.../virtualNetworks/vnet-hub-westus"
  #   rg_name = "rg-hub-global"
  #   vnet_name           = "vnet-hub-westus"
  # },
  # # Regional hub
  # {
  #   vnet_id             = "/subscriptions/12345678-.../virtualNetworks/vnet-hub-europe"
  #   rg_name = "rg-hub-europe"
  #   vnet_name           = "vnet-hub-europe"
  # }
]

#####################################################################################################################
#              Application Gateway (AGIC) Config
#####################################################################################################################
agic_appgw_sku_name     = "Standard_v2"
agic_appgw_sku_tier     = "Standard_v2"
agic_appgw_capacity     = 2
agic_enable_autoscaling = false
# agic_appgw_min_capacity = 2
# agic_appgw_max_capacity = 4
agic_appgw_frontend_port                 = 80
agic_appgw_frontend_port_name            = "http-port"
agic_appgw_private_ip_address_allocation = "Static"
agic_appgw_backend_pool_name             = "backend-pool"
agic_appgw_backend_http_settings_name    = "http-settings"
agic_appgw_cookie_based_affinity         = "Disabled"
agic_appgw_backend_port                  = 80
agic_appgw_protocol                      = "Http"
agic_appgw_request_timeout               = 60
agic_appgw_request_routing_rule_type     = "Basic"
agic_appgw_request_routing_rule_priority = 10
