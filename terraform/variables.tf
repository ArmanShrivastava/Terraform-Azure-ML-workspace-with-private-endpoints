variable "subscription_id" {
  description = "Azure subscription ID to deploy into. Leave null to use the Azure CLI's active subscription."
  type        = string
  default     = null
}

variable "tenant_id" {
  description = "Azure AD (Entra ID) tenant ID. Used for the Key Vault and for P2S VPN Azure AD authentication."
  type        = string
}

variable "admin_object_id" {
  description = "Object ID of the user or service principal applying this configuration. Granted Key Vault Administrator so secrets remain manageable under RBAC authorization."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short, lowercase, alphanumeric prefix used to name all resources (e.g. amlpvt)."
  type        = string
  default     = "amlpvt"
}

variable "tags" {
  description = "Additional tags applied to all resources."
  type        = map(string)
  default     = {}
}

# --- Networking ---------------------------------------------------------

variable "vnet_address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "gateway_subnet_prefix" {
  description = "Address prefix for the GatewaySubnet (VPN Gateway)."
  type        = list(string)
  default     = ["10.20.5.0/27"]
}

variable "pe_subnet_prefix" {
  description = "Address prefix for the private endpoints subnet (snet-pe)."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "compute_subnet_prefix" {
  description = "Address prefix for the AML compute subnet (snet-compute)."
  type        = list(string)
  default     = ["10.20.2.0/24"]
}

variable "dns_resolver_subnet_prefix" {
  description = "Address prefix for the Private DNS Resolver inbound endpoint subnet (snet-dns-resolver)."
  type        = list(string)
  default     = ["10.20.4.0/28"]
}

variable "jumpbox_subnet_prefix" {
  description = "Address prefix for the optional jumpbox subnet (snet-jumpbox)."
  type        = list(string)
  default     = ["10.20.3.0/24"]
}

# --- AML compute ---------------------------------------------------------

variable "compute_cluster_name" {
  description = "Name of the AML compute cluster. Referenced by training/job.yml."
  type        = string
  default     = "cpu-cluster"
}

variable "aml_compute_vm_size" {
  description = "VM SKU for the AML compute cluster nodes."
  type        = string
  default     = "Standard_DS3_v2"
}

variable "aml_compute_min_nodes" {
  description = "Minimum node count for the AML compute cluster."
  type        = number
  default     = 0
}

variable "aml_compute_max_nodes" {
  description = "Maximum node count for the AML compute cluster."
  type        = number
  default     = 2
}

# --- VPN -------------------------------------------------------------------

variable "vpn_client_address_pool" {
  description = "Address pool assigned to P2S VPN clients."
  type        = list(string)
  default     = ["172.16.0.0/24"]
}

variable "vpn_aad_audience" {
  description = "Application ID of the Azure VPN client app used for P2S Azure AD authentication. Defaults to Microsoft's well-known public Azure VPN client app ID."
  type        = string
  default     = "41b23e61-6c1e-4545-b367-cd054e0ed4b4"
}

# --- Jumpbox -----------------------------------------------------------------

variable "deploy_jumpbox" {
  description = "Whether to deploy the optional jumpbox VM in snet-jumpbox."
  type        = bool
  default     = false
}

variable "jumpbox_admin_username" {
  description = "Admin username for the jumpbox VM."
  type        = string
  default     = "azureuser"
}

variable "jumpbox_admin_ssh_public_key" {
  description = "SSH public key for the jumpbox VM admin user. Required when deploy_jumpbox is true."
  type        = string
  default     = ""

  validation {
    condition     = !var.deploy_jumpbox || length(var.jumpbox_admin_ssh_public_key) > 0
    error_message = "jumpbox_admin_ssh_public_key must be set when deploy_jumpbox is true."
  }
}

# --- Key Vault ---------------------------------------------------------------

variable "kv_purge_protection_enabled" {
  description = "Whether purge protection is enabled on the Key Vault. Disabled by default for easier demo teardown; once enabled it cannot be disabled."
  type        = bool
  default     = false
}
