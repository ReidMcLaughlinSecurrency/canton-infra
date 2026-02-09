provider "azurerm" {
  features {}
}

provider "azurerm" {
  alias           = "hub"
  subscription_id = local.subscriptions["hub"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "spoke"
  subscription_id = local.subscriptions["spoke"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "vault"
  subscription_id = local.subscriptions["vault"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "storage"
  subscription_id = local.subscriptions["storage"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "dns"
  subscription_id = local.subscriptions["dns"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "telemetry"
  subscription_id = local.subscriptions["telemetry"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "deployer"
  subscription_id = local.subscriptions["deployer"]
  features {}
  # resource_provider_registrations = "none"
}

provider "azapi" {}
