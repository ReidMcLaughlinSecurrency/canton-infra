
# Public IP for Application Gateway
resource "azurerm_public_ip" "agic" {
  name                = "${local.name}-public-ip"
  resource_group_name = local.rg_name
  location            = local.rg_location
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = lower("${local.name}")

  tags = merge(
    local.tags,
    {
      PublicIp = "${local.name}-public-ip"
    }
  )
}

# Application Gateway
resource "azurerm_application_gateway" "agic" {
  name                = local.name
  resource_group_name = local.rg_name
  location            = local.rg_location

  sku {
    name     = var.sku_name
    tier     = var.sku_tier
    capacity = var.enable_autoscaling ? null : var.capacity
  }

  # Autoscaling configuration (recommended for production)
  dynamic "autoscale_configuration" {
    for_each = var.enable_autoscaling ? [1] : []
    content {
      min_capacity = var.min_capacity
      max_capacity = var.max_capacity
    }
  }

  firewall_policy_id = var.waf_policy_id

  # Gateway IP Configuration
  gateway_ip_configuration {
    name      = "${local.name}-gwip"
    subnet_id = var.subnet_id
  }

  # Frontend port configurations
  frontend_port {
    name = var.frontend_port_name
    port = var.frontend_port
  }

  # Private frontend IP configuration
  frontend_ip_configuration {
    name                          = "${local.name}-frontend-private"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_address_allocation
    private_ip_address            = var.subnet_ip
  }

  # Public frontend IP configuration
  frontend_ip_configuration {
    name                 = "${local.name}-frontend-public"
    public_ip_address_id = azurerm_public_ip.agic.id
  }

  # Default backend address pool (required)
  backend_address_pool {
    name = var.backend_pool_name
  }

  # Default backend HTTP settings (required)
  backend_http_settings {
    name                  = var.backend_http_settings_name
    cookie_based_affinity = var.cookie_based_affinity
    port                  = var.backend_port
    protocol              = var.protocol
    request_timeout       = var.request_timeout
  }

  # Default HTTP listener for private IP
  http_listener {
    name                           = "${local.name}-listener-private"
    frontend_ip_configuration_name = "${local.name}-frontend-private"
    frontend_port_name             = var.frontend_port_name
    protocol                       = var.protocol
  }

  # Default HTTP listener for public IP
  http_listener {
    name                           = "${local.name}-listener-public"
    frontend_ip_configuration_name = "${local.name}-frontend-public"
    frontend_port_name             = var.frontend_port_name
    protocol                       = var.protocol
  }

  # Default request routing rule for private
  request_routing_rule {
    name                       = "${local.name}-routing-private"
    rule_type                  = var.request_routing_rule_type
    http_listener_name         = "${local.name}-listener-private"
    backend_address_pool_name  = var.backend_pool_name
    backend_http_settings_name = var.backend_http_settings_name
    priority                   = var.request_routing_rule_priority
  }

  # Default request routing rule for public
  request_routing_rule {
    name                       = "${local.name}-routing-public"
    rule_type                  = var.request_routing_rule_type
    http_listener_name         = "${local.name}-listener-public"
    backend_address_pool_name  = var.backend_pool_name
    backend_http_settings_name = var.backend_http_settings_name
    priority                   = var.request_routing_rule_priority + 1
  }

  # Lifecycle management
  lifecycle {
    ignore_changes = [
      backend_address_pool,
      backend_http_settings,
      http_listener,
      request_routing_rule,
      url_path_map,
      probe,
      frontend_port,
      frontend_ip_configuration,
      ssl_certificate,
      authentication_certificate,
      trusted_root_certificate,
      rewrite_rule_set,
      redirect_configuration,
      waf_configuration,
      autoscale_configuration,
      tags
    ]
  }

  tags = local.tags

  depends_on = [
    azurerm_public_ip.agic
  ]
}
