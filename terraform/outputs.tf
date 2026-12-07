output "resource_group_name" {
  description = "Name of the main resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the main resource group"
  value       = azurerm_resource_group.main.id
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.network.vnet_id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = module.network.vnet_name
}

output "app_gateway_subnet_id" {
  description = "Application Gateway subnet ID"
  value       = module.network.app_gateway_subnet_id
}

output "frontend_subnet_id" {
  description = "Frontend ACI subnet ID"
  value       = module.network.frontend_subnet_id
}

output "backend_subnet_id" {
  description = "Backend ACI subnet ID"
  value       = module.network.backend_subnet_id
}

output "database_subnet_id" {
  description = "PostgreSQL delegated subnet ID"
  value       = module.network.database_subnet_id
}
