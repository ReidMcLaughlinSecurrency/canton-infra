resource "azurerm_web_application_firewall_policy" "waf" {
  name                = local.name
  resource_group_name = local.rg_name
  location            = local.rg_location

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  # Common Managed Rules
  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }

  # Priority 10: Allow specific IPs (highest priority)
  dynamic "custom_rules" {
    for_each = length(var.allowed_ips) > 0 ? [1] : []
    content {
      name      = "allowips"
      priority  = 10
      rule_type = "MatchRule"
      action    = "Allow"

      match_conditions {
        match_variables {
          variable_name = "RemoteAddr"
        }
        operator           = "IPMatch"
        negation_condition = false
        match_values       = var.allowed_ips
      }
    }
  }

  # Priority 20: Allow specific countries
  dynamic "custom_rules" {
    for_each = length(var.allowed_countries) > 0 ? [1] : []
    content {
      name      = "allowcountries"
      priority  = 20
      rule_type = "MatchRule"
      action    = "Allow"

      match_conditions {
        match_variables {
          variable_name = "RemoteAddr"
        }
        operator           = "GeoMatch"
        negation_condition = false
        match_values       = var.allowed_countries
      }
    }
  }

  # Priority 100: Block everyone else (lowest priority)
  dynamic "custom_rules" {
    for_each = (length(var.allowed_ips) > 0 || length(var.allowed_countries) > 0) ? [1] : []
    content {
      name      = "blockothers"
      priority  = 100 # ← Run this LAST
      rule_type = "MatchRule"
      action    = "Block"

      match_conditions {
        match_variables {
          variable_name = "RemoteAddr"
        }
        operator           = "IPMatch"
        negation_condition = false
        match_values       = ["0.0.0.0/0"] # Block all IPv4
      }
    }
  }

  tags = local.tags
}
