variable "resource_group_name" {
  description = "Resource group for the container group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "container_group_name" {
  description = "Name of the Azure container group"
  type        = string
}

variable "container_name" {
  description = "Name of the container inside the group"
  type        = string
}

variable "subnet_id" {
  description = "Delegated subnet ID for the container group"
  type        = string
}

variable "image" {
  description = "Full container image reference"
  type        = string
}

variable "registry_server" {
  description = "Azure Container Registry login server"
  type        = string
}

variable "registry_username" {
  description = "Repository-scoped ACR token username"
  type        = string
}

variable "registry_password" {
  description = "Repository-scoped ACR token password"
  type        = string
  sensitive   = true
}

variable "cpu" {
  description = "CPU allocation"
  type        = string
}

variable "memory" {
  description = "Memory allocation in GB"
  type        = string
}

variable "container_port" {
  description = "Application port exposed inside the container"
  type        = number
}

variable "environment_variables" {
  description = "Non-sensitive container environment variables"
  type        = map(string)
  default     = {}
}

variable "secure_environment_variables" {
  description = "Sensitive container environment variables"
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "common_tags" {
  description = "Common Azure resource tags"
  type        = map(string)
  default     = {}
}
