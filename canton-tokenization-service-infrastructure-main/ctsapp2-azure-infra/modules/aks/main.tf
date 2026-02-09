# AKS CLUSTERS
module "aks_clusters" {
  source  = "Azure/aks/azurerm"
  version = "~> 11.0"

  # Basic Configuration
  resource_group_name = local.rg_name
  location            = local.rg_location
  cluster_name        = local.cluster.name
  prefix              = local.prefix

  private_cluster_enabled             = local.cluster.private_cluster_enabled
  private_cluster_public_fqdn_enabled = local.cluster.private_cluster_enabled

  # System Node Pool Configuration
  os_disk_size_gb             = local.cluster.system_node_pool_os_disk_size
  temporary_name_for_rotation = substr(replace(local.cluster.name, "-", ""), 0, 12)
  agents_availability_zones   = local.cluster.availability_zones

  # agents_size               = local.cluster.system_node_pool_vm_size
  # agents_count              = local.cluster.system_node_pool_count
  # Networking Configuration
  network_plugin      = "azure"
  network_plugin_mode = "overlay"
  vnet_subnet = {
    id = local.cluster.avm_subnet_id
  }

  # Network Profile
  net_profile_service_cidr   = var.net_profile_service_cidr
  net_profile_pod_cidr       = var.net_profile_pod_cidr
  net_profile_dns_service_ip = var.net_profile_dns_service_ip

  # Security & Identity
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  # For ArgoCD & Client Connection
  role_based_access_control_enabled = local.cluster.aks_enable_rbac
  rbac_aad_azure_rbac_enabled       = local.cluster.aks_enable_rbac
  rbac_aad_admin_group_object_ids   = local.cluster.aks_rbac_entra_group_ids

  # Monitoring
  log_analytics_workspace_enabled = var.enable_monitoring
  log_analytics_workspace = var.enable_monitoring ? {
    id                          = azurerm_log_analytics_workspace.aks[0].id
    name                        = azurerm_log_analytics_workspace.aks[0].name
    log_analytics_workspace_sku = "PerGB2018"
  } : null

  # Application Gateway Ingress Controller (AGIC)
  brown_field_application_gateway_for_ingress = {
    id        = local.cluster.application_gateway_id
    subnet_id = local.cluster.agic_subnet_id
  }

  # User Node Pools
  node_pools = {
    for pool_name, pool in local.cluster.user_node_pools :
    pool_name => {
      name       = substr(pool_name, 0, 12) # Azure limit is 12 chars
      vm_size    = pool.vm_size
      node_count = pool.node_count
      mode       = "User"
      zones      = pool.availability_zones

      # Subnet configuration
      vnet_subnet = {
        id = local.cluster.avm_subnet_id
      }

      # Disk configuration
      os_disk_size_gb = pool.os_disk_gb
      # os_disk_type    = coalesce(pool.os_disk_type, "Managed")

      # Auto-scaling configuration
      auto_scaling_enabled = pool.auto_scaling_enabled
      min_count            = pool.auto_scaling_enabled ? pool.min_count : null
      max_count            = pool.auto_scaling_enabled ? pool.max_count : null

      # Upgrade settings
      upgrade_settings = {
        drain_timeout_in_minutes      = coalesce(pool.drain_timeout, 0)
        node_soak_duration_in_minutes = coalesce(pool.node_soak_duration, 0)
        max_surge                     = coalesce(pool.max_surge, "10%")
      }

      # Node configuration
      node_labels = merge(
        pool.labels,
        {
          "pool-name" = pool_name
        }
      )

      # node_taints = pool.taints

      tags = merge(
        local.tags,
        pool.tags,
        {
          NodePool = pool_name
        }
      )
    }
  }

  tags = merge(
    local.tags,
    {
      ClusterName = local.cluster.name
    }
  )
}

# MONITORING (Optional)
resource "azurerm_log_analytics_workspace" "aks" {
  count               = var.enable_monitoring ? 1 : 0
  name                = local.monitoring_name
  location            = local.rg_location
  resource_group_name = local.rg_name
  sku                 = "PerGB2018"
  retention_in_days   = local.log_retention_days
  tags                = local.tags
}

# User Assigned Identities
resource "azurerm_user_assigned_identity" "workload" {
  for_each            = { for wi in local.workload_identities : wi.name => wi }
  name                = "${each.value.name}-uami"
  resource_group_name = local.rg_name
  location            = local.rg_location
  tags = merge(
    local.tags,
    {
      Purpose = "WorkloadIdentity"
      Cluster = "${each.value.cluster}"
    }
  )
  depends_on = [module.aks_clusters]
}

# Federated Identity Credential (one per subject)
resource "azurerm_federated_identity_credential" "workload" {
  for_each            = { for fed in local.federated_credentials : fed.name => fed }
  name                = each.value.name
  resource_group_name = local.rg_name
  parent_id           = azurerm_user_assigned_identity.workload[each.value.workload].id
  issuer              = module.aks_clusters.oidc_issuer_url
  audience            = ["api://AzureADTokenExchange"]
  subject             = "system:serviceaccount:${each.value.subject}"
  depends_on          = [module.aks_clusters, azurerm_user_assigned_identity.workload]
}

# Role Assignment
resource "azurerm_role_assignment" "assignments" {
  for_each             = { for ra in local.computed_role_assignments : ra.name => ra }
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = each.value.principal
  depends_on           = [module.aks_clusters, azurerm_user_assigned_identity.workload]
}
