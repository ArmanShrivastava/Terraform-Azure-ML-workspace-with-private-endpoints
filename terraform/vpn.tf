resource "azurerm_public_ip" "vpn_gateway" {
  name                = "${var.prefix}-pip-vpngw"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.tags
}

# Point-to-site VPN gateway authenticated via Entra ID (Azure AD), so clients
# connect with the OpenVPN client + their AAD credentials - no certificates
# to issue or rotate.
resource "azurerm_virtual_network_gateway" "this" {
  name                = "${var.prefix}-vpngw"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  type     = "Vpn"
  vpn_type = "RouteBased"
  sku      = "VpnGw1"

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gateway.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }

  vpn_client_configuration {
    address_space        = var.vpn_client_address_pool
    vpn_auth_types       = ["AAD"]
    vpn_client_protocols = ["OpenVPN"]

    aad_tenant   = "https://login.microsoftonline.com/${var.tenant_id}"
    aad_audience = var.vpn_aad_audience
    aad_issuer   = "https://sts.windows.net/${var.tenant_id}/"
  }

  tags = local.tags
}
