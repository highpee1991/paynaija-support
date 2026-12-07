terraform {
  backend "azurerm" {
    resource_group_name  = "rg-paynaija-tfstate"
    storage_account_name = "stpaynaijastate"
    container_name       = "tfstate"
    key                  = "paynaija-support.tfstate"

    use_azuread_auth = true
  }
}
