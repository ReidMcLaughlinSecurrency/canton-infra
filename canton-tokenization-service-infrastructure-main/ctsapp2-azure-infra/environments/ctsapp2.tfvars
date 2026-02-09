# Client Launchpad Sample variables

project_name    = "ctsapp2"
environment     = "dev"
location        = "eastus2"
subscription_id = "da147c23-4da4-4a85-8189-1828d8e86d62" # Target subscription_id of Canton Tokenization Service Dev
subscription_hub_id = "558115f0-36c6-4e83-aecb-10929c633b92"
vnet_create     = true
vnet_cidr_block = "10.11.0.0/16"

dns_public_zones = [{
  zone_name           = "ctsapp2"
  parent_zone_name    = "azb.launchpad.devx.systems"
  parent_zone_rg_name = "lcp-core-lab-rg"
}]

storage_create = true

keyvault_create         = true
keyvault_source_secrets = []
keyvault_source_name    = "lcp-core-lab-kv"
keyvault_source_rg      = "lcp-core-lab-rg"

postgres_create = true

# Application databases
postgres_databases = [
  "tokenization"
]

# A list of extensions to be allowed in the DB
postgres_extensions = [
  "btree_gist",
  "pg_trgm",
  "postgres_fdw",
  "pg_stat_statements"
]

# TODO We have to verify with IEU - NETWORKING CONFIGURATION# Ensure these don't overlap with your VNet or other services
aks_net_profile_service_cidr   = "172.20.0.0/16" # Service cluster IP range
aks_net_profile_pod_cidr       = "10.244.0.0/16" # Pod IP range (for overlay mode)
aks_net_profile_dns_service_ip = "172.20.0.10"   # Must be within service CIDR

aks_clusters = [
  # Launchpad Application Cluster
  {
    # kubernetes_version            = "1.29.2"
    name                          = "stack"
    system_node_pool_vm_size      = "Standard_D2s_v3" # For production, consider Standard_D4s_v3 or larger
    system_node_pool_count        = 2                 # Minimum 2 for HA, consider 3 for production
    system_node_pool_os_disk_size = 50                # GB, increase if needed for system workloads
    availability_zones            = [3, 2]            # Use all available zones for HA
    aks_enable_rbac               = true
    aks_rbac_entra_group_ids      = ["adafc838-c5ce-4dfe-9297-783ffa47931d"] #Entra group id
    user_node_pools = {
      userpool = {
        vm_size    = "Standard_D2s_v3" # 2 vCPUs, 8 GiB RAM
        node_count = 2
        min_count  = 2
        max_count  = 5
        os_disk_gb = 100
        # os_disk_type         = "Managed"
        auto_scaling_enabled = true
        availability_zones   = [3, 2]
        # subnet_override      = null # Uses cluster subnet if null
        drain_timeout      = 0
        node_soak_duration = 0
        max_surge          = "10%"
        labels = {
          workload    = "ctsapp2"
          environment = "dev"
          tier        = "control-plane"
        }
        tags = {
          type        = "ctsapp2"
          criticality = "high"
        }
        taints = [] # Add taints if needed, e.g., ["workload=argocd:NoSchedule"]
      }
    }
    workload_identities = [
      {
        name = "external-dns"
        subjects = [{
          name       = "main-sub"
          definition = "kube-system:public-external-dns"
          }
        ]
      },
      {
        name = "cert-manager"
        subjects = [{
          name       = "main-sub"
          definition = "cert-manager:cert-manager"
          }
        ]
      },
      {
        name = "external-secrets"
        subjects = [{
          name       = "main-sub"
          definition = "external-secrets:external-secrets"
          }
        ]
      },
      {
        name = "canton-tokenization"
        subjects = [{
          name       = "main-sub"
          definition = "canton-tokenization:canton-tokenization"
          }
        ]
      }
    ]
    role_assignments = [
      {
        name          = "kvsu-keyvault-ext-secs"
        role          = "Key Vault Secrets User"
        scope         = "keyvault"
        principal     = "workload"
        workload_name = "external-secrets"
      },
      {
        name          = "dzc-public-dns-ext-dns"
        role          = "DNS Zone Contributor"
        scope         = "public-dns"
        principal     = "workload"
        workload_name = "external-dns"
      },
      {
        name          = "dzc-public-dns-cert-mgr"
        role          = "DNS Zone Contributor"
        scope         = "public-dns"
        principal     = "workload"
        workload_name = "cert-manager"
      }
    ]

  }
]

vnet_peerings = []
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

dns_hub_private_zones = []

