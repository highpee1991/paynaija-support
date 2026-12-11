variable "resource_group_name" {
  description = "Resource group hosting the Application Gateway"
  type        = string
}

variable "location" {
  description = "Azure region for the Application Gateway"
  type        = string
}

variable "app_gateway_name" {
  description = "Name of the Application Gateway"
  type        = string
}

variable "subnet_id" {
  description = "Dedicated subnet ID for the Application Gateway"
  type        = string
}

variable "frontend_private_ip" {
  description = "Private IP address of the frontend ACI"
  type        = string
}

variable "backend_private_ip" {
  description = "Private IP address of the backend ACI"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}


variable "key_vault_identity_id" {
  description = "User-assigned managed identity ID used by Application Gateway to access Key Vault"
  type        = string
}

variable "key_vault_certificate_secret_id" {
  description = "Versionless Key Vault secret URI containing the TLS certificate"
  type        = string
}
