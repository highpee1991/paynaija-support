output "acr_id" {
  description = "Resource ID of the Azure Container Registry"
  value       = azurerm_container_registry.main.id
}


output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = azurerm_container_registry.main.name
}

output "acr_login_server" {
  description = "Login server used by container clients"
  value       = azurerm_container_registry.main.login_server
}

output "aci_identity_id" {
  description = "Resource ID of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.aci.id
}


output "aci_identity_principal_id" {
  description = "Principal ID of the user-assigned identity used for aci image pull"
  value       = azurerm_user_assigned_identity.aci.principal_id
}


# Frontend ACR token credentials
output "frontend_token_username" {
  description = "Username for the frontend ACR pull token"
  value       = azurerm_container_registry_token.frontend.name
}

output "frontend_token_password" {
  description = "Sensitive password for the frontend ACR pull token"
  value       = azurerm_container_registry_token_password.frontend.password1[0].value
  sensitive   = true
}

# Backend ACR token credentials
output "backend_token_username" {
  description = "Username for the backend ACR pull token"
  value       = azurerm_container_registry_token.backend.name
}
output "backend_token_password" {
  description = "Sensitive password for the backend ACR pull token"
  value       = azurerm_container_registry_token_password.backend.password1[0].value
  sensitive   = true
}
