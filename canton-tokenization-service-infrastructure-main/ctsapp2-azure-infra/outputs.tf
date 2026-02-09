output "resource_group_name" {
  description = "The name of the created Resource Group"
  value       = module.azure_rg.name
}

output "resource_group_id" {
  description = "The ID of the created Resource Group"
  value       = module.azure_rg.id
}

output "resource_group_location" {
  description = "The location of the created Resource Group"
  value       = module.azure_rg.location
}

output "project_name" {
  description = "The Name of the project"
  value       = var.project_name
}

output "aks_clusters" {
  description = "AKS cluster details"
  value       = local.output_clusters
  sensitive   = true
}

output "workload_identities" {
  description = "Workload identity details"
  value       = local.workload_identities
  sensitive   = false
}

output "workload_role_scope_map" {
  description = "Workload role scope mapping"
  value       = local.workload_role_scope_map
}

output "workload_principal_map" {
  description = "Workload principal scope mapping"
  value       = local.workload_principal_map
}

output "application_gateways" {
  description = "The IDs of the Application Gateways"
  value       = local.application_gateways
}

output "domain_name_servers" {
  value       = local.output_domain_name_servers
  description = "The Azure DNS nameservers for azx.launchpad.dtcc-da.com. Add these as NS records in the parent zone."
}

output "public_domains" {
  value       = local.output_public_domains
  description = "The Azure Public DNSs"
}

output "private_domains" {
  value       = local.output_private_domains
  description = "The Azure Private DNSs"
}

output "key_vault_id" {
  description = "The ID of the Key Vault (new or existing)"
  value       = local.kv_id
}

output "key_vault_name" {
  description = "The name of the Key Vault (new or existing)"
  value       = local.output_kv_name
}

output "postgres_id" {
  value = local.output_postgres_id
}

output "postgres_fqdn" {
  value = local.output_postgres_fqdn
}

output "postgres_name" {
  value = local.output_postgres_name
}

output "storage_account_id" {
  description = "The ID of the storage account (if created)"
  value       = local.sa_id
}

output "storage_account_name" {
  description = "The name of the storage account (if created)"
  value       = local.output_sa_name
}

output "storage_containers" {
  description = "IDs and names of created storage containers"
  value       = local.output_storage_containers
}

output "vnet_resource_id" {
  description = "The Resource ID of the VNet (new or existing)"
  value       = local.vnet_spoke_id
}

output "vnet_name" {
  description = "The name of the VNet (new or existing)."
  value       = local.vnet_spoke_name
}

output "subnets" {
  description = "The IDs of the subnets."
  value       = local.output_subnets
}

output "waf_ids" {
  description = "The IDs of all WAF policies created"
  value       = { for k, m in module.azure_waf : k => m.id }
}
