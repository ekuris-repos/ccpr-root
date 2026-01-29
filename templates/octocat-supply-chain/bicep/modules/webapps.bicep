// Azure Web Apps module for API and Frontend containers

@description('Environment name')
param environmentName string

@description('API app name')
param apiAppName string

@description('Frontend app name')
param frontendAppName string

@description('App Service Plan name')
param appServicePlanName string

@description('ACR name')
param acrName string

@description('ACR resource ID')
param acrResourceId string

@description('Docker image tag')
param imageTag string

@description('Location for resources')
param location string

@description('Log Analytics workspace ID')
param logAnalyticsWorkspaceId string

// Create App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: 'B1'
    tier: 'Basic'
    size: 'B1'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
  tags: {
    environment: environmentName
    application: 'OctoCAT-SupplyChain'
  }
}

// Create API Web App
resource apiWebApp 'Microsoft.Web/sites@2023-01-01' = {
  name: apiAppName
  location: location
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOCKER|${acrName}.azurecr.io/octocat-api:${imageTag}'
      acrUseManagedIdentityCreds: true
      alwaysOn: true
      appSettings: [
        {
          name: 'WEBSITES_ENABLE_APP_SERVICE_STORAGE'
          value: 'true'
        }
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://${acrName}.azurecr.io'
        }
        {
          name: 'NODE_ENV'
          value: 'production'
        }
        {
          name: 'DB_FILE'
          value: '/home/site/data/app.db'
        }
        {
          name: 'DB_ENABLE_WAL'
          value: 'true'
        }
        {
          name: 'DB_FOREIGN_KEYS'
          value: 'true'
        }
        {
          name: 'DB_TIMEOUT'
          value: '30000'
        }
        {
          name: 'API_CORS_ORIGINS'
          value: 'https://${frontendWebApp.properties.defaultHostName}'
        }
      ]
      cors: {
        allowedOrigins: [
          'https://${frontendWebApp.properties.defaultHostName}'
        ]
        supportCredentials: false
      }
    }
  }
  tags: {
    environment: environmentName
    application: 'OctoCAT-SupplyChain'
    component: 'api'
  }
}

// Create Frontend Web App
resource frontendWebApp 'Microsoft.Web/sites@2023-01-01' = {
  name: frontendAppName
  location: location
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOCKER|${acrName}.azurecr.io/octocat-frontend:${imageTag}'
      acrUseManagedIdentityCreds: true
      alwaysOn: true
      appSettings: [
        {
          name: 'WEBSITES_ENABLE_APP_SERVICE_STORAGE'
          value: 'false'
        }
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://${acrName}.azurecr.io'
        }
        {
          name: 'API_HOST'
          value: apiWebApp.properties.defaultHostName
        }
        {
          name: 'API_PORT'
          value: '80'
        }
      ]
    }
  }
  tags: {
    environment: environmentName
    application: 'OctoCAT-SupplyChain'
    component: 'frontend'
  }
}

// Get ACR resource for role assignments
resource acr 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: acrName
  scope: resourceGroup(split(acrResourceId, '/')[2], split(acrResourceId, '/')[4])
}

// Grant AcrPull role to API Web App
resource apiAcrPullRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(apiWebApp.id, acr.id, 'acrpull')
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')
    principalId: apiWebApp.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

// Grant AcrPull role to Frontend Web App
resource frontendAcrPullRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(frontendWebApp.id, acr.id, 'acrpull')
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')
    principalId: frontendWebApp.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

// Configure diagnostic settings for API
resource apiDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'api-diagnostics'
  scope: apiWebApp
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'AppServiceHTTPLogs'
        enabled: true
      }
      {
        category: 'AppServiceConsoleLogs'
        enabled: true
      }
      {
        category: 'AppServiceAppLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

// Configure diagnostic settings for Frontend
resource frontendDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'frontend-diagnostics'
  scope: frontendWebApp
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'AppServiceHTTPLogs'
        enabled: true
      }
      {
        category: 'AppServiceConsoleLogs'
        enabled: true
      }
      {
        category: 'AppServiceAppLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

output apiHostname string = apiWebApp.properties.defaultHostName
output frontendHostname string = frontendWebApp.properties.defaultHostName
output apiPrincipalId string = apiWebApp.identity.principalId
output frontendPrincipalId string = frontendWebApp.identity.principalId
