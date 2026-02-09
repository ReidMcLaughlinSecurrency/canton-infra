output "id" {
  description = "Id of created public DNS zone"
  value       = local.output_zone_id
}

output "name" {
  description = "Name of created public DNS zone"
  value       = local.output_zone_name
}

output "name_servers" {
  description = "Name Servers of created public DNS zone"
  value       = local.output_name_servers
}
