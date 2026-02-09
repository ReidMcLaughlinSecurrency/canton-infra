locals {
  name = var.name

  rg_name = var.rg_name

  rg_location = var.rg_location

  tags = merge(var.tags, { Name = var.name })
}
