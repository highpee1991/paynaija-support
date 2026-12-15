
data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                = var.vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true
  soft_delete_retention_days = 90
  purge_protection_enabled   = true

  # The vault endpoint is public, but access requires Azure RBAC.
  public_network_access_enabled = true
  network_acls {
    bypass         = "None"
    default_action = "Deny"

    virtual_network_subnet_ids = [
      var.app_gateway_subnet_id
    ]
  }

  tags = var.common_tags
}

resource "azurerm_user_assigned_identity" "application_gateway" {
  name                = var.identity_name
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.common_tags
}

resource "azurerm_role_assignment" "application_gateway_secret_reader" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.application_gateway.principal_id
}
