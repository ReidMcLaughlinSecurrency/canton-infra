output "id" {
  description = "Resource ID of the NS record used to delegate the subdomain from the parent DNS zone"
  value       = local.output_delegation_id
}

output "name" {
  description = "Relative name of the NS record within the parent DNS zone (e.g., subdomain being delegated)"
  value       = local.output_delegation_name
}

output "fqdn" {
  description = "Fully qualified domain name of the delegated subdomain (e.g., subdomain.parentzone.com)"
  value       = local.output_delegation_fqdn
}
