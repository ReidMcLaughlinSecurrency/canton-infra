locals {
  name = var.cluster.name

  rg_name = var.rg_name

  rg_id = var.rg_id

  rg_location = var.rg_location

  tags = merge(var.tags, { Name = local.name })

  kv_id = var.kv_id

  sa_id = var.sa_id

  prefix = var.prefix

  cluster = var.cluster

  private_dns_list = var.private_dns_list

  public_dns_list = var.public_dns_list

  log_retention_days = var.log_retention_days

  monitoring_name = var.monitoring_name

  # Parse SKU response
  # all_skus = try(jsondecode(data.azapi_resource_list.compute_skus.output).value, [])

  # Build VM size to zones mapping for the specified location
  # vm_size_to_zones = {
  #   for sku in local.all_skus :
  #   sku.name => sort(distinct(flatten([
  #     for loc_info in try(sku.locationInfo, []) :
  #     try(loc_info.zones, [])
  #     if try(upper(loc_info.location), "") == upper(replace(var.location, " ", ""))
  #   ])))
  #   if try(length(sku.locationInfo), 0) > 0 &&
  #   contains(try(sku.locations, []), upper(replace(var.location, " ", ""))) &&
  #   try(sku.resourceType, "") == "virtualMachines" &&
  #   length(flatten([
  #     for loc_info in try(sku.locationInfo, []) :
  #     try(loc_info.zones, [])
  #     if try(upper(loc_info.location), "") == upper(replace(var.location, " ", ""))
  #   ])) > 0
  # }

  # role assignments
  role_assignments = [for ra in var.role_assignments : merge(ra, {
    name    = lower(replace("${local.cluster.name}-${ra.name}", "[^a-z0-9-]", ""))
    cluster = local.cluster.name
    })
  ]

  # Workload-Identity
  workload_identities = [
    for wi in var.workload_identities : merge(wi, {
      name    = lower(replace("${local.cluster.name}-${wi.name}", "[^a-z0-9-]", ""))
      cluster = local.cluster.name
    })
  ]

  # Flatten for federated credentials - create one credential per subject
  federated_credentials = flatten([
    for wi in local.workload_identities : [
      for subject in wi.subjects : {
        name     = lower(replace("${wi.name}-${subject.name}", "[^a-z0-9-]", ""))
        subject  = subject.definition
        workload = wi.name
        cluster  = wi.cluster
      }
    ]
  ])

  role_scope_map = {
    rg = [{
      name = "resource-group"
      id   = local.rg_id
    }]
    keyvault = [{
      name = "key-vault"
      id   = local.kv_id
    }]
    storage = [{
      name = "storage"
      id   = local.sa_id
    }]
    subnet = [{
      name = "subnet"
      id   = local.cluster.avm_subnet_id
    }]
    cluster = [{
      name = "cluster"
      id   = module.aks_clusters.aks_id
    }]
    "private-dns" = local.private_dns_list
    "public-dns"  = local.public_dns_list
  }

  principal_map = merge(
    {
      cluster = module.aks_clusters.cluster_identity.principal_id
      agic    = module.aks_clusters.ingress_application_gateway.ingress_application_gateway_identity[0].object_id
    },
    { for wi in local.workload_identities : "${wi.name}" => azurerm_user_assigned_identity.workload[wi.name].principal_id }
  )

  computed_role_assignments = flatten([
    for ra in local.role_assignments : [
      for scope in lookup(local.role_scope_map, ra.scope, []) : {
        name  = "${ra.name}-${scope.name}"
        role  = ra.role
        scope = scope.id
        principal = ((ra.principal == "external") ? ra.external_principal_id
          : (ra.principal == "workload") ? lookup(local.principal_map, "${ra.cluster}-${ra.workload_name}")
        : lookup(local.principal_map, ra.principal, null)) # configuration error would throw during plan
      }
    ]
  ])
}
