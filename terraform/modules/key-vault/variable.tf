
variable "resource_group_name" {
  description = "Resource group hosting the Key Vault"
  type        = string
}

variable "location" {
  description = "Azure region for the Key Vault"
  type        = string
}

variable "vault_name" {
  description = "Globally unique Key Vault name"
  type        = string
}

variable "identity_name" {
  description = "User-assigned identity for Application Gateway"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
variable "app_gateway_subnet_id" {
  description = "Application Gateway subnet authorized to access Key Vault"
  type        = string
}
