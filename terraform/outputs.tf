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


output "nat_gateway_public_ip" {
  description = "Static public IP used for outbound traffic from ACI subnets"
  value       = module.network.nat_gateway_public_ip
}


output "acr_id" {
  description = "Resource ID of the Azure Container Registry"
  value       = module.container_registry.acr_id
}

output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = module.container_registry.acr_name
}

output "acr_login_server" {
  description = "Login server used by container clients"
  value       = module.container_registry.acr_login_server
}

output "aci_identity_id" {
  description = "Resource ID of the user-assigned managed identity"
  value       = module.container_registry.aci_identity_id
}

output "aci_identity_principal_id" {
  description = "Principal ID of the user-assigned identity used for aci image pull"
  value       = module.container_registry.aci_identity_principal_id
}


output "frontend_token_username" {
  description = "Username for the frontend ACR pull token"
  value       = module.container_registry.frontend_token_username
}


output "frontend_token_password" {
  description = "Sensitive password for the frontend ACR pull token"
  value       = module.container_registry.frontend_token_password
  sensitive   = true
}

output "backend_token_username" {
  description = "Username for the backend ACR pull token"
  value       = module.container_registry.backend_token_username
}

output "backend_token_password" {
  description = "Sensitive password for the backend ACR pull token"
  value       = module.container_registry.backend_token_password
  sensitive   = true
}

output "frontend_aci_id" {
  description = "Frontend container group resource ID"
  value       = module.frontend_aci.container_group_id
}

output "frontend_aci_private_ip" {
  description = "Frontend container group private IP"
  value       = module.frontend_aci.private_ip_address
}

output "backend_aci_id" {
  description = "Backend container group resource ID"
  value       = module.backend_aci.container_group_id
}

output "backend_aci_private_ip" {
  description = "Backend container group private IP"
  value       = module.backend_aci.private_ip_address
}


output "postgres_server_fqdn" {
  description = "Private PostgreSQL server FQDN"
  value       = module.database.server_fqdn
}

output "postgres_database_name" {
  description = "PostgreSQL database name"
  value       = module.database.database_name
}



output "application_gateway_id" {
  description = "Resource ID of the Application Gateway"
  value       = module.application_gateway.application_gateway_id
}

output "application_gateway_public_ip" {
  description = "Public IP address of the Application Gateway"
  value       = module.application_gateway.application_gateway_public_ip
}
