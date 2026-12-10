output "container_group_id" {
  description = "ID of the Azure container group"
  value       = azurerm_container_group.main.id
}

output "private_ip_address" {
  description = "Private IP address assigned to the container group"
  value       = azurerm_container_group.main.ip_address
}
