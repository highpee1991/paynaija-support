
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for the infrastructure"
  type        = string
  default     = "East US"
}

variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
  default     = "paynaija-support-desk"
}

variable "environment" {
  description = "Environment for resource naming and tagging"
  type        = string
  default     = "dev"
}


variable "common_tags" {
  description = "Tags applied to shared infrastructure resources"
  type        = map(string)

  default = {
    Project     = "paynaija-support-desk"
    Environment = "dev"
    managed_by  = "terraform"
  }
}


variable "postgres_admin_password" {
  description = "Administrator password for PostgreSQL Flexible Server"
  type        = string
  sensitive   = true
}


variable "image_tag" {
  description = "Docker image version to deploy"
  type        = string
  default     = "dev"
}
variable "alert_email" {
  description = "Email address for Azure Monitor alert notifications."
  type        = string
  sensitive   = true
}
