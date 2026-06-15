locals {
  aml_workspace_principal_id = azurerm_machine_learning_workspace.this.identity[0].principal_id
}

# ACR: pull (run jobs) and push (build/promote images) using the workspace's
# system-assigned identity, since admin credentials are disabled on the registry.
resource "azurerm_role_assignment" "aml_acr_pull" {
  scope                = azurerm_container_registry.this.id
  role_definition_name = "AcrPull"
  principal_id         = local.aml_workspace_principal_id
}

resource "azurerm_role_assignment" "aml_acr_push" {
  scope                = azurerm_container_registry.this.id
  role_definition_name = "AcrPush"
  principal_id         = local.aml_workspace_principal_id
}

# Key Vault: RBAC authorization is enabled, so the workspace identity needs an
# explicit role to read/write connection secrets and credentials.
resource "azurerm_role_assignment" "aml_kv_admin" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = local.aml_workspace_principal_id
}

# Storage: data plane access for datastores (blob) and compute instance file
# shares (file).
resource "azurerm_role_assignment" "aml_storage_blob" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = local.aml_workspace_principal_id
}

resource "azurerm_role_assignment" "aml_storage_file" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage File Data Privileged Contributor"
  principal_id         = local.aml_workspace_principal_id
}

# Grant the deploying user/principal Key Vault Administrator too, otherwise
# nobody can manage secrets once RBAC authorization replaces access policies.
resource "azurerm_role_assignment" "admin_kv_admin" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.admin_object_id
}
