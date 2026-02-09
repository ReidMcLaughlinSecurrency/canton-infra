output "id" {
  description = "The ID of the Application Gateway"
  value       = azurerm_application_gateway.agic.id
}

output "name" {
  description = "The name of the Application Gateway"
  value       = azurerm_application_gateway.agic.name
}

output "public_ip_address" {
  description = "The public IP address of the Application Gateway"
  value       = azurerm_public_ip.agic.ip_address
}

output "public_ip_fqdn" {
  description = "The FQDN of the Application Gateway public IP"
  value       = azurerm_public_ip.agic.fqdn
}

output "frontend_ip_configuration" {
  description = "The frontend IP configuration of the Application Gateway"
  value = {
    private_ip = azurerm_application_gateway.agic.frontend_ip_configuration[0].private_ip_address
    public_ip  = azurerm_public_ip.agic.ip_address
  }
}

output "backend_address_pools" {
  description = "The backend address pools"
  value = {
    for pool in azurerm_application_gateway.agic.backend_address_pool : pool.name => pool.id
  }
}
