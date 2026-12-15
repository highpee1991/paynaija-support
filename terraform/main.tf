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
module "database" {
  source = "./modules/database"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  server_name = "paynaija-support-dev-2026"

  delegated_subnet_id = module.network.database_subnet_id
  virtual_network_id  = module.network.vnet_id

  administrator_login    = "paynaijaowner"
  administrator_password = var.postgres_admin_password

  database_name = "paynaija"

  common_tags = var.common_tags
}
module "frontend_aci" {
  source = "./modules/container-instances"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  container_group_name = "aci-paynaija-frontend-dev"
  container_name       = "paynaija-frontend"

  subnet_id = module.network.frontend_subnet_id

  image = "${module.container_registry.acr_login_server}/paynaija-frontend:${var.image_tag}"

  registry_server   = module.container_registry.acr_login_server
  registry_username = module.container_registry.frontend_token_username
  registry_password = module.container_registry.frontend_token_password

  cpu            = "0.5"
  memory         = "1.5"
  container_port = 80

  environment_variables = {
    API_BASE_URL = ""
  }

  common_tags = var.common_tags
}
module "backend_aci" {
  source = "./modules/container-instances"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  container_group_name = "aci-paynaija-backend-dev"
  container_name       = "paynaija-backend"

  subnet_id = module.network.backend_subnet_id

  image = "${module.container_registry.acr_login_server}/paynaija-backend:${var.image_tag}"

  registry_server   = module.container_registry.acr_login_server
  registry_username = module.container_registry.backend_token_username
  registry_password = module.container_registry.backend_token_password

  cpu            = "1.0"
  memory         = "2.0"
  container_port = 3000

  environment_variables = {
    PGHOST     = module.database.server_fqdn
    PGPORT     = "5432"
    PGUSER     = module.database.administrator_login
    PGDATABASE = module.database.database_name
    PGSSLMODE  = "require"
  }

  secure_environment_variables = {
    PGPASSWORD = var.postgres_admin_password
  }

  depends_on = [module.database]

  common_tags = var.common_tags
}
module "application_gateway" {
  source = "./modules/application-gateway"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  app_gateway_name = "appgw-paynaija-support-dev"

  subnet_id = module.network.app_gateway_subnet_id

  frontend_private_ip = module.frontend_aci.private_ip_address
  backend_private_ip  = module.backend_aci.private_ip_address

  key_vault_identity_id = module.key_vault.application_gateway_identity_id

  key_vault_certificate_secret_id = "https://kvpaynaijasupporttls.vault.azure.net/secrets/paynaija-support-tls/"

  depends_on = [module.key_vault]

  common_tags = var.common_tags
}
module "key_vault" {
  source = "./modules/key-vault"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  vault_name            = "kvpaynaijasupporttls"
  identity_name         = "id-paynaija-appgw-kv-dev"
  app_gateway_subnet_id = module.network.app_gateway_subnet_id

  common_tags = var.common_tags
}
module "monitoring" {
  source = "./modules/monitoring"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  frontend_aci_id        = module.frontend_aci.container_group_id
  backend_aci_id         = module.backend_aci.container_group_id
  application_gateway_id = module.application_gateway.application_gateway_id
  postgres_server_id     = module.database.server_id
  alert_email            = var.alert_email

  common_tags = var.common_tags
}
