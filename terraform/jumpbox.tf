# Optional in-VNet agent VM (no public IP) for troubleshooting private DNS /
# connectivity without going through the VPN client. Disabled by default.
resource "azurerm_network_interface" "jumpbox" {
  count = var.deploy_jumpbox ? 1 : 0

  name                = "${var.prefix}-nic-jumpbox"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.jumpbox.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "jumpbox" {
  count = var.deploy_jumpbox ? 1 : 0

  name                = "${var.prefix}-jumpbox"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  size                = "Standard_B2s"

  admin_username = var.jumpbox_admin_username
  network_interface_ids = [
    azurerm_network_interface.jumpbox[0].id,
  ]

  admin_ssh_key {
    username   = var.jumpbox_admin_username
    public_key = var.jumpbox_admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = local.tags
}
