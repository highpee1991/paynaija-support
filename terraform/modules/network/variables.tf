variable "resource_group_name" {
  description = "Name of the resource group hosting the network resources"
  type        = string
}

variable "location" {
  description = "Azure region for the network"
  type        = string
}

variable "vnet_name" {
  description = "Name of the Azure virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space allocated to the Virtual Network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_gateway_subnet_name" {
  description = "Application Gateway subnet name"
  type        = string
  default     = "snet-app-gateway"
}

variable "frontend_subnet_name" {
  description = "Frontend ACI subnet name"
  type        = string
  default     = "snet-frontend-aci"
}

variable "backend_subnet_name" {
  description = "Backend ACI subnet name"
  type        = string
  default     = "snet-backend-aci"
}

variable "database_subnet_name" {
  description = "PostgreSQL delegated subnet name"
  type        = string
  default     = "snet-postgresql"
}

variable "common_tags" {
  description = "Tags applied to network resources"
  type        = map(string)

  default = {}
}


variable "app_gateway_subnet_prefix" {
  description = "CIDR range for the Application Gateway subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "frontend_subnet_prefix" {
  description = "CIDR range for the frontend ACI subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "backend_subnet_prefix" {
  description = "CIDR range for the backend ACI subnet"
  type        = string
  default     = "10.0.3.0/24"
}

variable "database_subnet_prefix" {
  description = "CIDR range for the PostgreSQL subnet"
  type        = string
  default     = "10.0.4.0/28"
}
