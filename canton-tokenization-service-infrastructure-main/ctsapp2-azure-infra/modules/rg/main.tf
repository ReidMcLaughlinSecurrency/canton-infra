# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = local.name
  location = local.location
  tags     = local.tags
}

# If not by current Terraform NetworkWatcherRG gets created by Azure VNet Events.
# so for newly created launchpad for decommissioning current terraform owns the resource.
resource "azurerm_network_watcher" "watcher" {
  count               = local.network_watcher
  name                = "NetworkWatcherRG"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}
