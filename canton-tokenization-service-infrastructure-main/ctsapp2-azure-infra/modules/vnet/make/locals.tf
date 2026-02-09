locals {
  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  name = var.name

  address_space = var.address_space

  enable_telemetry = var.enable_telemetry

  tags = merge(var.tags, { Name = local.name })

  subnets = { for s in var.subnets : s.name => s }

  output_name = module.vnet.name

  output_id = module.vnet.resource_id

  output_subnets = [
    for subnet in module.vnet.subnets : {
      id               = subnet.resource_id
      name             = subnet.name
      address_prefixes = local.subnets[subnet.name].address_prefixes // INFO: reading from input
    }
  ]
}
