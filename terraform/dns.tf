locals {
  # Private DNS zones required for fully-private resolution of each PaaS
  # service's private endpoint.
  private_dns_zones = {
    aml_api       = "privatelink.api.azureml.ms"
    aml_notebooks = "privatelink.notebooks.azure.net"
    keyvault      = "privatelink.vaultcore.azure.net"
    acr           = "privatelink.azurecr.io"
    blob          = "privatelink.blob.core.windows.net"
    file          = "privatelink.file.core.windows.net"
  }
}

resource "azurerm_private_dns_zone" "this" {
  for_each = local.private_dns_zones

  name                = each.value
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags
}

# Link every zone to the VNet so in-VNet resolvers (and anything pointed at
# Azure-provided DNS) return the private endpoint A records. Registration is
# disabled because records are created by each private endpoint's DNS zone
# group, not by VM auto-registration.
resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = azurerm_private_dns_zone.this

  name                  = "${each.key}-link"
  resource_group_name   = azurerm_resource_group.this.name
  private_dns_zone_name = each.value.name
  virtual_network_id    = azurerm_virtual_network.this.id
  registration_enabled  = false
  tags                  = local.tags
}
