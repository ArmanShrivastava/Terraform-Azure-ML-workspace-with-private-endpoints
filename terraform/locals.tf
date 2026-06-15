resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
  numeric = true
}

locals {
  tags = merge({
    project = "azureml-private-tf"
  }, var.tags)

  resource_group_name = "${var.prefix}-rg"
  vnet_name           = "${var.prefix}-vnet"

  storage_account_name = lower("${replace(var.prefix, "-", "")}st${random_string.suffix.result}")
  key_vault_name       = "${var.prefix}-kv-${random_string.suffix.result}"
  acr_name             = lower("${replace(var.prefix, "-", "")}acr${random_string.suffix.result}")

  aml_workspace_name = "${var.prefix}-mlw"
  log_analytics_name = "${var.prefix}-law"
  app_insights_name  = "${var.prefix}-appi"
}
