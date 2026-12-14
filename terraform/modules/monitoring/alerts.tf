
# Shared email notification destination.
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-paynaija-alerts-dev"
  resource_group_name = var.resource_group_name
  short_name          = "paynaija"
  enabled             = true

  email_receiver {
    name                    = "paynaija-alert-recipient"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  tags = var.common_tags
}

# Alert when Application Gateway has an unhealthy backend host.
resource "azurerm_monitor_metric_alert" "app_gateway_unhealthy_hosts" {
  name                = "alert-paynaija-appgw-unhealthy"
  resource_group_name = var.resource_group_name
  scopes              = [var.application_gateway_id]

  description = "Application Gateway has one or more unhealthy backend hosts."
  severity    = 1
  enabled     = true

  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name      = "UnhealthyHostCount"
    aggregation      = "Average"
    operator         = "GreaterThanOrEqual"
    threshold        = 1
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = var.common_tags
}

# Alert when PostgreSQL CPU utilization exceeds 80%.
resource "azurerm_monitor_metric_alert" "postgres_cpu" {
  name                = "alert-paynaija-postgres-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.postgres_server_id]

  description = "PostgreSQL CPU utilization is above 80%."
  severity    = 2
  enabled     = true

  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
    metric_name      = "cpu_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = var.common_tags
}

# Alert when PostgreSQL storage utilization exceeds 80%.
resource "azurerm_monitor_metric_alert" "postgres_storage" {
  name                = "alert-paynaija-postgres-storage"
  resource_group_name = var.resource_group_name
  scopes              = [var.postgres_server_id]

  description = "PostgreSQL storage utilization is above 80%."
  severity    = 2
  enabled     = true

  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
    metric_name      = "storage_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = var.common_tags
}
