# Static Public Ip used by the NAT Gateway for outbound connnectivity
resource "azurerm_public_ip" "nat" {
  name                = "pip-paynaija-nat-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  allocation_method = "Static"
  sku               = "Standard"
  ip_version        = "IPv4"

  tags = var.common_tags
}

# NAT Gateway provides outbound internet connectivity for private ACI subnets
resource "azurerm_nat_gateway" "main" {
  name                = "nat-paynaija-support-dev"
  location            = var.location
  resource_group_name = var.resource_group_name

  sku_name                = "Standard"
  idle_timeout_in_minutes = 10

  tags = var.common_tags
}

# Attach the static IP to the NAT Gateway
resource "azurerm_nat_gateway_public_ip_association" "main" {
  nat_gateway_id       = azurerm_nat_gateway.main.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

# Enable NAT Gateway for the frontend ACI subnet
resource "azurerm_subnet_nat_gateway_association" "frontend" {
  subnet_id      = azurerm_subnet.frontend.id
  nat_gateway_id = azurerm_nat_gateway.main.id
}

# Enable NAT Gateway for the backend ACI subnet
resource "azurerm_subnet_nat_gateway_association" "backend" {
  subnet_id      = azurerm_subnet.backend.id
  nat_gateway_id = azurerm_nat_gateway.main.id
}
