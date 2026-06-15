output "resource_group_name" {
  description = "Name of the resource group containing all resources."
  value       = azurerm_resource_group.this.name
}

output "virtual_network_id" {
  description = "ID of the VNet."
  value       = azurerm_virtual_network.this.id
}

output "subnet_ids" {
  description = "IDs of each subnet, keyed by role."
  value = {
    gateway      = azurerm_subnet.gateway.id
    pe           = azurerm_subnet.pe.id
    compute      = azurerm_subnet.compute.id
    dns_resolver = azurerm_subnet.dns_resolver.id
    jumpbox      = azurerm_subnet.jumpbox.id
  }
}

output "machine_learning_workspace_name" {
  description = "Name of the Azure ML workspace."
  value       = azurerm_machine_learning_workspace.this.name
}

output "machine_learning_workspace_id" {
  description = "Resource ID of the Azure ML workspace."
  value       = azurerm_machine_learning_workspace.this.id
}

output "compute_cluster_name" {
  description = "Name of the AML compute cluster (used by training/job.yml)."
  value       = azurerm_machine_learning_compute_cluster.this.name
}

output "key_vault_uri" {
  description = "Vault URI of the Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}

output "container_registry_login_server" {
  description = "Login server (hostname) of the ACR."
  value       = azurerm_container_registry.this.login_server
}

output "storage_account_name" {
  description = "Name of the storage account backing the workspace."
  value       = azurerm_storage_account.this.name
}

output "dns_resolver_inbound_endpoint_ip" {
  description = "Private IP of the DNS Resolver inbound endpoint. Use this as a conditional-forward target for privatelink.* zones from on-prem/hybrid DNS servers."
  value       = azurerm_private_dns_resolver_inbound_endpoint.this.ip_configurations[0].private_ip_address
}

output "vpn_gateway_public_ip" {
  description = "Public IP address of the P2S VPN gateway."
  value       = azurerm_public_ip.vpn_gateway.ip_address
}

output "jumpbox_private_ip" {
  description = "Private IP of the jumpbox VM, if deployed."
  value       = var.deploy_jumpbox ? azurerm_network_interface.jumpbox[0].private_ip_address : null
}
