output "id" {
  description = "The Resource ID of the WAF policy"
  value       = azurerm_web_application_firewall_policy.waf.id
}

output "name" {
  description = "The name of the waf"
  value       = local.name
}


