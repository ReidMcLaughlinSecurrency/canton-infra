
output "cluster" {
  description = "AKS cluster details"
  value = {
    id                  = module.aks_clusters.aks_id
    name                = module.aks_clusters.aks_name
    fqdn                = module.aks_clusters.cluster_fqdn
    ca_data             = module.aks_clusters.cluster_ca_certificate
    agentpool_client_id = try(module.aks_clusters.kubelet_identity[0].client_id, null)
  }
  sensitive = true
}

output "workload_identities" {
  description = "Workload identity details"
  value = {
    for k, v in azurerm_user_assigned_identity.workload : k => {
      id           = v.id
      client_id    = v.client_id
      principal_id = v.principal_id
      tenant_id    = v.tenant_id
    }
  }
}

output "role_scope_map" {
  description = "Workload role scope mapping"
  value       = local.role_scope_map
}

output "principal_map" {
  description = "Workload principal scope mapping"
  value       = local.principal_map
}
