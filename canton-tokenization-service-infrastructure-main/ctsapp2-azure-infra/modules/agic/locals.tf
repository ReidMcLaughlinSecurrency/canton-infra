locals {
  name = var.name

  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  tags = merge(var.tags, {
    Name = local.name
  })
}
