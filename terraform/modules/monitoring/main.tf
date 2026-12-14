
resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-paynaija-support-dev"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.common_tags
}

# Frontend ACI logs, events and metrics.
resource "azurerm_monitor_diagnostic_setting" "frontend_aci" {
  name                           = "diag-paynaija-frontend"
  target_resource_id             = var.frontend_aci_id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.main.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "ContainerInstanceLog"
  }

  enabled_log {
    category = "ContainerEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# Backend ACI logs, events and metrics.
resource "azurerm_monitor_diagnostic_setting" "backend_aci" {
  name                           = "diag-paynaija-backend"
  target_resource_id             = var.backend_aci_id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.main.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "ContainerInstanceLog"
  }

  enabled_log {
    category = "ContainerEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# Application Gateway access logs and metrics.
resource "azurerm_monitor_diagnostic_setting" "application_gateway" {
  name                           = "diag-paynaija-appgw"
  target_resource_id             = var.application_gateway_id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.main.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# PostgreSQL server logs, sessions and metrics.
resource "azurerm_monitor_diagnostic_setting" "postgresql" {
  name                           = "diag-paynaija-postgresql"
  target_resource_id             = var.postgres_server_id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.main.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "PostgreSQLLogs"
  }

  enabled_log {
    category = "PostgreSQLFlexSessions"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
