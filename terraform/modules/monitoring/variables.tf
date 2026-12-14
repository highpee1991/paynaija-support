
variable "resource_group_name" {
  description = "Resource group hosting PayNaija monitoring."
  type        = string
}

variable "location" {
  description = "Azure region for monitoring resources."
  type        = string
}

variable "frontend_aci_id" {
  description = "Frontend Azure Container Instance resource ID."
  type        = string
}

variable "backend_aci_id" {
  description = "Backend Azure Container Instance resource ID."
  type        = string
}

variable "application_gateway_id" {
  description = "Application Gateway resource ID."
  type        = string
}

variable "postgres_server_id" {
  description = "PostgreSQL Flexible Server resource ID."
  type        = string
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}

variable "alert_email" {
  description = "Email address for Azure Monitor alert notifications."
  type        = string
  sensitive   = true
}
