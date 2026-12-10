variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "server_name" {
  description = "Globally unique PostgreSQL server name"
  type        = string
}

variable "delegated_subnet_id" {
  type = string
}

variable "virtual_network_id" {
  type = string
}

variable "administrator_login" {
  type    = string
  default = "paynaijaowner"
}

variable "administrator_password" {
  type      = string
  sensitive = true
}

variable "database_name" {
  type    = string
  default = "paynaija"
}

variable "common_tags" {
  type    = map(string)
  default = {}
}
