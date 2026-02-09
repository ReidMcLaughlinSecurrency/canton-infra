output "id" {
  description = "The ID of the Key Vault"
  value       = local.kv_id
}

output "seeded" {
  description = "The name of the Secret names that are seeded"
  value       = local.seeded
}
