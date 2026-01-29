# Terraform configuration for OctoCAT Supply Chain Management
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Backend configuration for remote state (uncomment and configure as needed)
  # backend "azurerm" {
  #   resource_group_name  = "terraform-state-rg"
  #   storage_account_name = "tfstate"
  #   container_name       = "tfstate"
  #   key                  = "octocat-supply-chain.tfstate"
  # }
}

provider "azurerm" {
  features {}
}

# Local variables
locals {
  unique_suffix = substr(md5(azurerm_resource_group.main.id), 0, 8)
  api_app_name  = "${var.app_name}-api-${var.environment}-${local.unique_suffix}"
  frontend_app_name = "${var.app_name}-frontend-${var.environment}-${local.unique_suffix}"
  app_service_plan_name = "${var.app_name}-plan-${var.environment}-${local.unique_suffix}"
  log_analytics_name = "${var.app_name}-logs-${var.environment}-${local.unique_suffix}"
  
  common_tags = {
    Environment = var.environment
    Application = "OctoCAT-SupplyChain"
    ManagedBy   = "Terraform"
  }
}

# Resource Group (assumes it already exists)
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# Get reference to ACR (assumes it exists in production resource group)
data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.acr_resource_group_name
}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = local.log_analytics_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = local.common_tags
}

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = local.app_service_plan_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = "B1"

  tags = local.common_tags
}

# API Web App
resource "azurerm_linux_web_app" "api" {
  name                = local.api_app_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true
    
    application_stack {
      docker_image_name   = "${var.acr_name}.azurecr.io/octocat-api:${var.image_tag}"
      docker_registry_url = "https://${var.acr_name}.azurecr.io"
    }

    cors {
      allowed_origins     = ["https://${azurerm_linux_web_app.frontend.default_hostname}"]
      support_credentials = false
    }
  }

  app_settings = {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "true"
    DOCKER_REGISTRY_SERVER_URL          = "https://${var.acr_name}.azurecr.io"
    DOCKER_ENABLE_CI                    = "true"
    NODE_ENV                            = "production"
    DB_FILE                             = "/home/site/data/app.db"
    DB_ENABLE_WAL                       = "true"
    DB_FOREIGN_KEYS                     = "true"
    DB_TIMEOUT                          = "30000"
    API_CORS_ORIGINS                    = "https://${azurerm_linux_web_app.frontend.default_hostname}"
  }

  tags = merge(local.common_tags, {
    Component = "api"
  })
}

# Frontend Web App
resource "azurerm_linux_web_app" "frontend" {
  name                = local.frontend_app_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true
    
    application_stack {
      docker_image_name   = "${var.acr_name}.azurecr.io/octocat-frontend:${var.image_tag}"
      docker_registry_url = "https://${var.acr_name}.azurecr.io"
    }
  }

  app_settings = {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    DOCKER_REGISTRY_SERVER_URL          = "https://${var.acr_name}.azurecr.io"
    DOCKER_ENABLE_CI                    = "true"
    API_HOST                            = azurerm_linux_web_app.api.default_hostname
    API_PORT                            = "80"
  }

  tags = merge(local.common_tags, {
    Component = "frontend"
  })
}

# Role Assignment: API AcrPull
resource "azurerm_role_assignment" "api_acr_pull" {
  scope                = data.azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_linux_web_app.api.identity[0].principal_id
}

# Role Assignment: Frontend AcrPull
resource "azurerm_role_assignment" "frontend_acr_pull" {
  scope                = data.azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_linux_web_app.frontend.identity[0].principal_id
}

# Monitor Diagnostic Settings for API
resource "azurerm_monitor_diagnostic_setting" "api" {
  name                       = "api-diagnostics"
  target_resource_id         = azurerm_linux_web_app.api.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  enabled_log {
    category = "AppServiceAppLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# Monitor Diagnostic Settings for Frontend
resource "azurerm_monitor_diagnostic_setting" "frontend" {
  name                       = "frontend-diagnostics"
  target_resource_id         = azurerm_linux_web_app.frontend.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  enabled_log {
    category = "AppServiceAppLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
