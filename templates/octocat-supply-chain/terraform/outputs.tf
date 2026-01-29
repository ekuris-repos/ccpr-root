output "api_url" {
  description = "URL of the API application"
  value       = "https://${azurerm_linux_web_app.api.default_hostname}"
}

output "frontend_url" {
  description = "URL of the Frontend application"
  value       = "https://${azurerm_linux_web_app.frontend.default_hostname}"
}

output "api_hostname" {
  description = "Hostname of the API application"
  value       = azurerm_linux_web_app.api.default_hostname
}

output "frontend_hostname" {
  description = "Hostname of the Frontend application"
  value       = azurerm_linux_web_app.frontend.default_hostname
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "api_principal_id" {
  description = "Principal ID of the API managed identity"
  value       = azurerm_linux_web_app.api.identity[0].principal_id
}

output "frontend_principal_id" {
  description = "Principal ID of the Frontend managed identity"
  value       = azurerm_linux_web_app.frontend.identity[0].principal_id
}
