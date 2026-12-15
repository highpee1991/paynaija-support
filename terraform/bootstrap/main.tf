terraform {
  required_version = ">=1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}


resource "azurerm_resource_group" "state" {
  name     = "rg-paynaija-tfstate"
  location = "eastus"

  tags = {
    project     = "paynaija-support-desk"
    purpose     = "terraform-state"
    environment = "shared"
  }
}

resource "azurerm_storage_account" "state" {
  name                            = "stpaynaijastate"
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  blob_properties {
    delete_retention_policy {
      days = 7
    }
  }

  tags = {
    project = "paynaija-support-desk"
    purpose = "terraform-state"
  }
}


resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}


resource "azurerm_role_assignment" "state_blob_access" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.principal_object_id
  principal_type       = "User"
}


resource "azurerm_role_assignment" "github_actions_state_blob_access" {
  scope = "${azurerm_storage_account.state.id}/blobServices/default/containers/${azurerm_storage_container.state.name}"

  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}


resource "azurerm_role_assignment" "github_actions_resource_reader" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Reader"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to replace the frontend and backend ACI groups.
resource "azurerm_role_assignment" "github_actions_aci_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Azure Container Instances Contributor Role"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to join the delegated ACI subnets.
resource "azurerm_role_assignment" "github_actions_frontend_subnet" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/virtualNetworks/vnet-paynaija-support-dev/subnets/snet-frontend-aci"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_actions_backend_subnet" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/virtualNetworks/vnet-paynaija-support-dev/subnets/snet-backend-aci"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow Application Gateway configuration updates and subnet access.
resource "azurerm_role_assignment" "github_actions_app_gateway" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/applicationGateways/appgw-paynaija-support-dev"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_actions_app_gateway_subnet" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/virtualNetworks/vnet-paynaija-support-dev/subnets/snet-app-gateway"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow Application Gateway configuration to use its existing public IP.
resource "azurerm_role_assignment" "github_actions_app_gateway_public_ip" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/publicIPAddresses/pip-paynaija-appgw-dev"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to assign the existing Application Gateway identity.
resource "azurerm_role_assignment" "github_actions_app_gateway_identity" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-paynaija-appgw-kv-dev"

  role_definition_name = "Managed Identity Operator"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow the current Azure user to configure Azure Monitor resources.
resource "azurerm_role_assignment" "user_monitoring_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Monitoring Contributor"
  principal_id         = var.principal_object_id
  principal_type       = "User"
}

resource "azurerm_role_assignment" "user_log_analytics_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Log Analytics Contributor"
  principal_id         = var.principal_object_id
  principal_type       = "User"
}

# Allow GitHub Actions to configure Azure Monitor resources.
resource "azurerm_role_assignment" "github_actions_monitoring_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Monitoring Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_actions_log_analytics_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev"
  role_definition_name = "Log Analytics Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to join the Application Gateway subnet to its NSG.
resource "azurerm_role_assignment" "github_actions_app_gateway_nsg" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.Network/networkSecurityGroups/nsg-paynaija-app-gateway-dev"

  role_definition_name = "Network Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to manage Key Vault configuration and network ACLs.
resource "azurerm_role_assignment" "github_actions_key_vault" {
  scope = "/subscriptions/${var.subscription_id}/resourceGroups/rg-paynaija-support-dev/providers/Microsoft.KeyVault/vaults/kvpaynaijasupporttls"

  role_definition_name = "Key Vault Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}
