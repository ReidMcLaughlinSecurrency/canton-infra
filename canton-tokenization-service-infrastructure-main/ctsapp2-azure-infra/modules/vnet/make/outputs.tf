output "id" {
  description = "The Resource ID of the New VNet"
  value       = local.output_id
}

output "name" {
  description = "The name of the New VNet"
  value       = local.output_name
}

output "subnets" {
  description = "The IDs and Names of the subnets."
  value       = local.output_subnets
}

