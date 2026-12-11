
output "key_vault_id" {
  description = "Key Vault resource ID"
  value       = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  description = "Key Vault URI"
  value       = azurerm_key_vault.main.vault_uri
}

output "application_gateway_identity_id" {
  description = "User-assigned identity resource ID for Application Gateway"
  value       = azurerm_user_assigned_identity.application_gateway.id
}

output "application_gateway_identity_principal_id" {
  description = "Principal ID of the Application Gateway identity"
  value       = azurerm_user_assigned_identity.application_gateway.principal_id
}
