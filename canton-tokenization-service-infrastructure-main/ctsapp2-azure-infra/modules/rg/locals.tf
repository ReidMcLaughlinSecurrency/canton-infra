locals {
  name = var.name

  location = var.location

  network_watcher = var.network_watcher ? 1 : 0

  tags = merge(var.tags, { Name = var.name })
}
