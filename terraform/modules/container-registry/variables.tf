variable "resource_group_name" {
  description = "Resource group where the container registry will be deployed"
  type        = string
}

variable "location" {
  description = "Location where the container registry will be deployed"
  type        = string
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name"
  type        = string
}


variable "identity_name" {
  description = "Name of the user-assigned managed identity for the image pull"
  type        = string
}

variable "common_tags" {
  description = "Tags applied to container registry resources"
  type        = map(string)
  default     = {}
}
