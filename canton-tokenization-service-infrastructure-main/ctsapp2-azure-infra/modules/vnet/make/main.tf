module "vnet" {
  source           = "Azure/avm-res-network-virtualnetwork/azurerm"
  version          = "0.12.0"
  parent_id        = local.rg_id
  location         = local.rg_location
  name             = local.name
  address_space    = local.address_space
  subnets          = local.subnets
  enable_telemetry = local.enable_telemetry
  tags             = local.tags
}
