output "id" {
  description = "The ID of the Key Vault (new or existing))"
  value       = local.kv_id
}

output "name" {
  description = "The name of the Key Vault (new or existing)"
  value       = local.kv_name
}
