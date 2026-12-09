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


module "container_registry" {
  source = "./modules/container-registry"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  acr_name      = "paynaijasupportdev"
  identity_name = "id-paynaija-aci-pull-dev"

  common_tags = var.common_tags
}
