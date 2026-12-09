# Application Gateway Network Security Group
resource "azurerm_network_security_group" "app_gateway" {
  name                = "nsg-paynaija-app-gateway-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.common_tags
}

#Frontend ACI Network Security Group
resource "azurerm_network_security_group" "frontend" {
  name                = "nsg-paynaija-frontend-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.common_tags
}

#Backend ACI Network Security Group
resource "azurerm_network_security_group" "backend" {
  name                = "nsg-paynaija-backend-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.common_tags
}

#PostgreSQL Network Security Group
resource "azurerm_network_security_group" "database" {
  name                = "nsg-paynaija-database-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.common_tags
}


# Application Gateway: Allow HTTP
resource "azurerm_network_security_rule" "app_gateway_http" {
  name                       = "allow-http"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "80"
  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_gateway.name
}

# Application Gateway: Allow HTTPS
resource "azurerm_network_security_rule" "app_gateway_https" {
  name                       = "allow-https"
  priority                   = 110
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "443"
  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_gateway.name
}

# Application Gateway: Allow Azure Gateway Manager
resource "azurerm_network_security_rule" "app_gateway_manager" {
  name                       = "allow-gateway-manager"
  priority                   = 120
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "65200-65535"
  source_address_prefix      = "GatewayManager"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_gateway.name
}

# Application Gateway: Allow Azure Load Balancer health probes
resource "azurerm_network_security_rule" "app_gateway_health_probe" {
  name                       = "allow-azure-load-balancer"
  priority                   = 130
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "AzureLoadBalancer"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_gateway.name
}


# PostgresSQL: Allow backend ACI to connect
resource "azurerm_network_security_rule" "database_from_backend" {
  name                       = "allow-backend-postgresql"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "5432"
  source_address_prefix      = "10.0.3.0/24"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.database.name
}

# PostgreSQL: Allow internal subnet communication
resource "azurerm_network_security_rule" "database_internal" {
  name                       = "allow-postgresql-internal"
  priority                   = 110
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "5432"
  source_address_prefix      = "10.0.4.0/28"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.database.name
}

# postgreSQL: Allow outbound access to azure Storage
resource "azurerm_network_security_rule" "database_storage" {
  name                       = "allow-postgresql-storage"
  priority                   = 100
  direction                  = "Outbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "443"
  source_address_prefix      = "*"
  destination_address_prefix = "Storage"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.database.name
}


# Frontend ACI: Allow Application Gateway HTTP traffic
resource "azurerm_network_security_rule" "frontend_from_app_gateway_http" {
  name                       = "allow-app-gateway-http"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "80"
  source_address_prefix      = "10.0.1.0/24"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.frontend.name
}

# Backend ACI: Allow Application Gateway API traffic
resource "azurerm_network_security_rule" "backend_from_app_gateway_api" {
  name                       = "allow-app-gateway-api"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "3000"
  source_address_prefix      = "10.0.1.0/24"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.backend.name
}


# PostgreSQL: Deny other Vnet inbound traffic
resource "azurerm_network_security_rule" "database_deny_other_vnet" {
  name                       = "deny-other-vnet-inbound"
  priority                   = 200
  direction                  = "Inbound"
  access                     = "Deny"
  protocol                   = "*"
  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "VirtualNetwork"
  destination_address_prefix = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.database.name
}
