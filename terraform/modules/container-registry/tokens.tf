# Frontend repository: pull-only access
resource "azurerm_container_registry_scope_map" "frontend" {
  name                    = "frontend-pull-scope"
  container_registry_name = azurerm_container_registry.main.name
  resource_group_name     = var.resource_group_name

  actions = [
    "repositories/paynaija-frontend/content/read",
  ]

  description = "Pull-only access to the PayNaija frontend repository"
}

resource "azurerm_container_registry_token" "frontend" {
  name                    = "aci-frontend-pull"
  container_registry_name = azurerm_container_registry.main.name
  resource_group_name     = var.resource_group_name
  scope_map_id            = azurerm_container_registry_scope_map.frontend.id
}


resource "azurerm_container_registry_token_password" "frontend" {
  container_registry_token_id = azurerm_container_registry_token.frontend.id

  password1 {
    expiry = "2027-06-09T00:00:00Z"
  }
}


# Backend repository: pull-only access
resource "azurerm_container_registry_scope_map" "backend" {
  name                    = "backend-pull-scope"
  container_registry_name = azurerm_container_registry.main.name
  resource_group_name     = var.resource_group_name

  actions = [
    "repositories/paynaija-backend/content/read",
  ]

  description = "Pull-only access to the PayNaija backend repository"
}

resource "azurerm_container_registry_token" "backend" {
  name                    = "aci-backend-pull"
  container_registry_name = azurerm_container_registry.main.name
  resource_group_name     = var.resource_group_name
  scope_map_id            = azurerm_container_registry_scope_map.backend.id
}


resource "azurerm_container_registry_token_password" "backend" {
  container_registry_token_id = azurerm_container_registry_token.backend.id

  password1 {
    expiry = "2027-06-09T00:00:00Z"
  }
}
