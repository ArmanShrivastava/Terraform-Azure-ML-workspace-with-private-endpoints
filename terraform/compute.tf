resource "azurerm_machine_learning_compute_cluster" "this" {
  name                          = var.compute_cluster_name
  location                      = azurerm_resource_group.this.location
  machine_learning_workspace_id = azurerm_machine_learning_workspace.this.id

  vm_priority = "Dedicated"
  vm_size     = var.aml_compute_vm_size

  subnet_resource_id     = azurerm_subnet.compute.id
  node_public_ip_enabled = false

  scale_settings {
    min_node_count                       = var.aml_compute_min_nodes
    max_node_count                       = var.aml_compute_max_nodes
    scale_down_nodes_after_idle_duration = "PT30M"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags

  # Make sure egress (NAT gateway) and the AML NSG rules are wired up before
  # nodes are scaled up, otherwise the first node provisioning can fail.
  depends_on = [
    azurerm_subnet_nat_gateway_association.compute,
    azurerm_subnet_network_security_group_association.compute,
  ]
}
