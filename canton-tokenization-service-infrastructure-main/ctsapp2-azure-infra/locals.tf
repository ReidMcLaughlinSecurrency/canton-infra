locals {
  subscription_spoke_id = var.subscription_spoke_id != null && var.subscription_spoke_id != "" ? var.subscription_spoke_id : var.subscription_id

  subscription_hub_id = var.subscription_hub_id != null && var.subscription_hub_id != "" ? var.subscription_hub_id : local.subscription_spoke_id

  subscription_dns_hub_id = var.subscription_dns_hub_id != null && var.subscription_dns_hub_id != "" ? var.subscription_dns_hub_id : local.subscription_hub_id

  subscription_vault_hub_id = var.subscription_vault_hub_id != null && var.subscription_vault_hub_id != "" ? var.subscription_vault_hub_id : local.subscription_hub_id

  subscription_storage_hub_id = var.subscription_storage_hub_id != null && var.subscription_storage_hub_id != "" ? var.subscription_storage_hub_id : local.subscription_hub_id

  subscription_telemetry_hub_id = var.subscription_telemetry_hub_id != null && var.subscription_telemetry_hub_id != "" ? var.subscription_telemetry_hub_id : local.subscription_hub_id

  subscription_deployer_hub_id = var.subscription_deployer_hub_id != null && var.subscription_deployer_hub_id != "" ? var.subscription_deployer_hub_id : local.subscription_hub_id

  subscriptions = {
    spoke     = local.subscription_spoke_id
    hub       = local.subscription_hub_id
    dns       = local.subscription_dns_hub_id
    vault     = local.subscription_vault_hub_id
    storage   = local.subscription_storage_hub_id
    telemetry = local.subscription_telemetry_hub_id
    deployer  = local.subscription_deployer_hub_id
  }

  environment = var.environment

  prefix = var.prefix

  project = "${var.prefix}-${var.project_name}"

  project_environment = "${local.project}-${local.environment}"

  postgres_create = var.postgres_create

  tags = merge(
    var.tags,
    {
      Environment             = local.environment
      ManagedBy               = "Terraform"
      ProjectName             = local.project
      SubscriptionId          = local.subscription_spoke_id
      HubSubscriptionId       = local.subscription_hub_id
      DNSSubscriptionId       = local.subscription_dns_hub_id
      VaultSubscriptionId     = local.subscription_vault_hub_id
      TelemetrySubscriptionId = local.subscription_telemetry_hub_id
      DeployerSubscriptionId  = local.subscription_deployer_hub_id
      # Timestamp   = timestamp()
    }
  )
  # Naming conversion
  name = replace(lower("${local.project}-${local.environment}"), "[^a-z0-9-]", "")

  # Must be globally unique, lowercase, 3–24 chars, only letters + numbers and Azure Storage Account names cannot contain hyphens
  sa_name = "${replace(local.name, "/[^a-z0-9]/", "")}sa"

  rg_name = "${local.name}-rg"

  pg_name = "${local.name}-pg"

  vnet_name = "${local.name}-vnet"

  kv_name = "${local.name}-kv"

  cluster_monitoring_name = "${local.name}-aks-law"

  kv_source_name = var.keyvault_source_name

  kv_source_rg_name = var.keyvault_source_rg

  kv_source_secret_names = var.keyvault_source_secrets

  kv_create = var.keyvault_create ? 1 : 0

  kv_fetch = length(local.kv_source_secret_names) > 0 ? 1 : 0

  kv_input_secrets = { for k, v in var.keyvault_secrets : k => jsonencode(v) }

  kv_fetched_secrets = local.kv_fetch > 0 ? module.azure_kv_fetch[0].secrets : {}

  kv_seed_secrets = merge({}, local.kv_input_secrets, local.kv_fetched_secrets)

  kv_seed = local.kv_create > 0 && length(local.kv_seed_secrets) > 0 ? 1 : 0

  vnet_peerings = var.vnet_peerings

  vnet_address_space = [var.vnet_cidr_block]

  private_postgres_domain_create = local.postgres_create

  private_postgres_domain_url = "postgres.database.azure.com" // Info: Ex: boa.dev.postgres.database.azure.com

  dns_public_zones = [
    for zone in var.dns_public_zones : {
      name                = zone.parent_zone_rg_name != null && zone.parent_zone_rg_name != "" ? "${zone.zone_name}" : zone.zone_name
      zone_name           = zone.parent_zone_rg_name != null && zone.parent_zone_rg_name != "" ? "${zone.zone_name}.${zone.parent_zone_name}" : "${zone.zone_name}.${zone.parent_zone_name}"
      parent_zone_name    = zone.parent_zone_name
      parent_zone_rg_name = zone.parent_zone_rg_name
    }
  ]

  private_postgres_zone_name = "${local.project_environment}.postgres"

  dns_private_zones = [
    for zone in concat(var.dns_private_zones, local.private_postgres_domain_create ? [{
      zone_name        = local.private_postgres_zone_name
      parent_zone_name = "database.azure.com"
      }] : []) : {
      name                 = zone.zone_name
      zone_name            = "${zone.zone_name}.${zone.parent_zone_name}"
      rg_name              = local.rg_name
      registration_enabled = false
    }
  ]

  dns_hub_private_zones = var.dns_hub_private_zones

  # Subnet
  # All subnets as /24 for consistency
  # ["10.10.0.0/24", "10.10.1.0/24", "10.10.2.0/24"]

  # normalize cluster names
  named_clusters = {
    for i, cluster in var.aks_clusters : cluster.name => merge(cluster, {
      prefix = substr(lower(replace("${local.project}-${cluster.name}-${local.environment}", "/[^a-z0-9-]/", "")), 0, 60)
    })
  }

  clusters = {
    for idx, cluster in values(local.named_clusters) : cluster.name => merge(cluster, {
      name              = "${cluster.prefix}-aks"
      avm_subnet_name   = "${cluster.prefix}-avm-sn"
      agic_subnet_name  = "${cluster.prefix}-agic-sn"
      agic_gateway_name = "${cluster.prefix}-agic"
      avm_address_space = (
        cluster.avm_address_space != null && length(trimspace(cluster.avm_address_space)) > 0
        ? cluster.avm_address_space
        : cidrsubnet(var.vnet_cidr_block, 8, idx + 10) # ["10.10.10.0/24", "10.10.11.0/24", "10.10.12.0/24"]
      )
      agic_address_space = (
        cluster.agic_address_space != null && length(trimspace(cluster.agic_address_space)) > 0
        ? cluster.agic_address_space
        : cidrsubnet(var.vnet_cidr_block, 8, idx + 20) # ["10.10.20.0/24", "10.10.21.0/24", "10.10.22.0/24"]
      )
    })
  }

  postgres_subnet_name = var.postgres_create ? substr(lower(replace("${local.project}-database-${local.environment}-pg-sn", "/[^a-z0-9-]/", "")), 0, 80) : null

  vnet_create = var.vnet_create ? 1 : 0

  vnet_external_name = var.vnet_external_name

  vnet_external_rg_name = var.vnet_external_rg_name

  vnet_external = (local.vnet_create == 0 && local.vnet_external_name != null && local.vnet_external_name != "") ? 1 : 0

  vnet_spoke_id = (local.vnet_create > 0 ? module.azure_vnet_make[0].id
  : local.vnet_external > 0 ? module.azure_vnet_external[0].id : null)

  vnet_spoke_name = (local.vnet_create > 0 ? module.azure_vnet_make[0].name
  : local.vnet_external > 0 ? module.azure_vnet_external[0].name : null)

  vnet_spoke_rg_name = (local.vnet_create > 0 ? module.azure_rg.name
  : local.vnet_external > 0 ? local.vnet_external_rg_name : null)

  vnet_database_private_subnets = var.postgres_create ? [
    {
      subnet_name : local.postgres_subnet_name,
      address_space : ((var.vnet_database_subnet_address_space != null && var.vnet_database_subnet_address_space != "")
      ? var.vnet_database_subnet_address_space : cidrsubnet(var.vnet_cidr_block, 8, 0)) # Start at 0 ["10.10.0.0/24", "10.10.1.0/24", "10.10.2.0/24"]
    }
  ] : []

  vnet_database_subnets = {
    for subnet in local.vnet_database_private_subnets :
    subnet.subnet_name => {
      name                  = subnet.subnet_name
      address_prefixes      = [subnet.address_space]
      defaultOutboundAccess = var.vnet_defaultOutboundAccess
      delegations = [
        {
          name = "postgresql-delegation"
          service_delegation = {
            name = "Microsoft.DBforPostgreSQL/flexibleServers"
          }
        }
      ]
    }
  }

  vnet_avm_subnets = {
    for cluster in local.clusters :
    cluster.avm_subnet_name => {
      name                  = cluster.avm_subnet_name
      address_prefixes      = [cluster.avm_address_space]
      defaultOutboundAccess = var.vnet_defaultOutboundAccess
    }
  }

  vnet_agic_subnets = {
    for cluster in local.clusters :
    cluster.agic_subnet_name => {
      name                  = cluster.agic_subnet_name
      address_prefixes      = [cluster.agic_address_space]
      defaultOutboundAccess = var.vnet_defaultOutboundAccess
      # delegation = [
      #   {
      #     name = "app-gateway-delegation"
      #     service_delegation = {
      #       name = "Microsoft.Network/applicationGateways"
      #     }
      #   }
      # ]
      # private_endpoint_network_policies = "Disabled"
    }
  }

  vnet_subnets = merge(local.vnet_avm_subnets, local.vnet_database_subnets, local.vnet_agic_subnets)

  vnet_subnets_names = [for name in local.vnet_subnets : name]

  kv_id = local.kv_create > 0 ? module.azure_kv_make[0].id : null

  external_subnets = flatten([for vnet in module.azure_vnet_external : vnet.subnets])

  make_subnets = flatten([for vnet in module.azure_vnet_make : vnet.subnets])

  output_subnets = concat(local.external_subnets, local.make_subnets)

  subnets_by_name = { for subnet in local.output_subnets : subnet.name => subnet }

  output_kv_name = local.kv_create > 0 ? module.azure_kv_make[0].name : null

  delegated_subnet_id = length(local.vnet_database_private_subnets) > 0 ? local.subnets_by_name[local.postgres_subnet_name].id : null

  output_clusters = {
    for k, v in module.azure_aks : k => v.cluster
  }

  workload_identities = {
    for k, v in module.azure_aks : k => v.workload_identities
  }

  workload_role_scope_map = {
    for k, v in module.azure_aks : k => v.role_scope_map
  }

  workload_principal_map = {
    for k, v in module.azure_aks : k => v.principal_map
  }

  application_gateways = {
    for k, gateway in module.azure_agic : k => {
      id                        = gateway.id
      name                      = gateway.name
      public_ip_address         = gateway.public_ip_address
      public_ip_fqdn            = gateway.public_ip_fqdn
      frontend_ip_configuration = gateway.frontend_ip_configuration
      backend_address_pools     = gateway.backend_address_pools
    }
  }

  waf_policies = tolist(
    (
      length(var.waf_policies) > 0 && var.agic_appgw_sku_name == "WAF_v2"
    )
    ? concat(
      var.waf_policies,
      [
        {
          name              = "common"
          allowed_ips       = []
          allowed_countries = []
        }
      ]
    )
    : var.waf_policies
  )

  waf_policy_id = var.agic_appgw_sku_name == "WAF_v2" ? module.azure_waf["common"].id : null

  storage_create      = var.storage_create ? 1 : 0
  sa_external_name    = var.storage_external_name
  sa_external_rg_name = var.storage_external_rg_name
  sa_external         = (local.storage_create == 0 && local.sa_external_name != null && local.sa_external_rg_name != "") ? 1 : 0

  # Determine storage account ID based on create or external
  sa_id = var.storage_create ? module.azure_storage_account_make[0].id : (
    local.sa_external == 1 ? module.azure_storage_account_fetch[0].id : ""
  )

  output_sa_name = var.storage_create ? module.azure_storage_account_make[0].name : (
    local.sa_external == 1 ? module.azure_storage_account_fetch[0].name : ""
  )

  storage_containers = {
    for c in var.storage_containers : c.name => merge(c, {
      name = join("-", compact([
        local.project,
        c.name,
        local.environment,
        "sc"
      ]))
    })
  }

  output_storage_containers = {
    for k, v in module.azure_storage_container_make :
    k => {
      id   = v.id
      name = v.name
    }
  }

  output_domain_name_servers = {
    for k, dns in module.azure_dns_public : k => dns.name_servers
  }

  output_public_domains = [for name, dns in module.azure_dns_public : { name = name, zone_name : dns.name }]

  output_private_domains = [for name, dns in module.azure_dns_private : { name = name, zone_name : dns.name }]

  output_postgres_id = local.postgres_create ? module.azure_postgres[0].id : null

  output_postgres_fqdn = local.postgres_create ? module.azure_postgres[0].fqdn : null

  output_postgres_name = local.postgres_create ? module.azure_postgres[0].name : null
}
