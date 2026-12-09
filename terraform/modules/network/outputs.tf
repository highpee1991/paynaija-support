output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "app_gateway_subnet_id" {
  description = "ID of the Application Gateway subnet"
  value       = azurerm_subnet.app_gateway.id
}

output "frontend_subnet_id" {
  description = "ID of the Frontend ACI subnet"
  value       = azurerm_subnet.frontend.id
}

output "backend_subnet_id" {
  description = "ID of the Backend ACI subnet"
  value       = azurerm_subnet.backend.id
}

output "database_subnet_id" {
  description = "ID of the PostgreSQL subnet"
  value       = azurerm_subnet.database.id
}


output "nat_gateway_public_ip" {
  description = "Static public IP used for outbound traffic from ACI subnets"
  value       = azurerm_public_ip.nat.ip_address
}
