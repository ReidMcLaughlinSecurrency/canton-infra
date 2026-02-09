# Data source to reference external VNet
data "azurerm_virtual_network" "external" {
  name                = local.name
  resource_group_name = local.rg_name
}
