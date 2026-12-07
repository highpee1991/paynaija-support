resource "azurerm_resource_group" "main" {
  name     = "rg-paynaija-support-dev"
  location = var.location

  tags = var.common_tags
}

module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  vnet_name = "vnet-paynaija-support-dev"

  common_tags = var.common_tags
}
