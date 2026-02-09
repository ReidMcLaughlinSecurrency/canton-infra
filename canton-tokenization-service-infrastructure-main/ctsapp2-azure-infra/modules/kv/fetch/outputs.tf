output "id" {
  description = "The ID of the Key Vault"
  value       = local.kv_id
}

output "secrets" {
  description = "Secrets key and value"
  value       = local.output_secrets
  sensitive = true
}
