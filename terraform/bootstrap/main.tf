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
