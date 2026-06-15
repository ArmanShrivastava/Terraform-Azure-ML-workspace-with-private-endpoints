# Private DNS Resolver: gives hybrid clients (on-prem DNS servers, or a VPN
# client's resolver) a target IP inside the VNet that can resolve the
# privatelink.* zones linked above via Azure-provided DNS.
resource "azurerm_private_dns_resolver" "this" {
  name                = "${var.prefix}-dnsresolver"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  virtual_network_id  = azurerm_virtual_network.this.id

  tags = local.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  name                    = "${var.prefix}-dnsresolver-in"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = azurerm_resource_group.this.location

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = azurerm_subnet.dns_resolver.id
  }

  tags = local.tags
}
