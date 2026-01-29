// Main Bicep template for OctoCAT Supply Chain Management
// Deploys Azure Web Apps with Log Analytics for monitoring

@description('Environment name (e.g., staging, production)')
param environmentName string

@description('Base name for the application resources')
param appName string

@description('Name of the Azure Container Registry')
param acrName string

@description('Docker image tag to deploy')
param imageTag string = 'latest'

@description('Location for all resources')
param location string = resourceGroup().location

// Generate unique suffix for resource names
var uniqueSuffix = uniqueString(resourceGroup().id)
var apiAppName = '${appName}-api-${environmentName}-${uniqueSuffix}'
var frontendAppName = '${appName}-frontend-${environmentName}-${uniqueSuffix}'
var appServicePlanName = '${appName}-plan-${environmentName}-${uniqueSuffix}'
var logAnalyticsName = '${appName}-logs-${environmentName}-${uniqueSuffix}'

// Get reference to existing ACR in production resource group
var acrResourceGroup = endsWith(environmentName, 'production') ? resourceGroup().name : replace(resourceGroup().name, environmentName, 'production')
var acrResourceId = resourceId(acrResourceGroup, 'Microsoft.ContainerRegistry/registries', acrName)

// Deploy Log Analytics workspace for monitoring
module logAnalytics 'modules/logAnalytics.bicep' = {
  name: 'logAnalytics-deployment'
  params: {
    name: logAnalyticsName
    location: location
  }
}

// Deploy Web Apps (API and Frontend)
module webApps 'modules/webapps.bicep' = {
  name: 'webapps-deployment'
  params: {
    environmentName: environmentName
    apiAppName: apiAppName
    frontendAppName: frontendAppName
    appServicePlanName: appServicePlanName
    acrName: acrName
    acrResourceId: acrResourceId
    imageTag: imageTag
    location: location
    logAnalyticsWorkspaceId: logAnalytics.outputs.workspaceId
  }
}

// Outputs for CI/CD pipeline
output apiUrl string = 'https://${webApps.outputs.apiHostname}'
output frontendUrl string = 'https://${webApps.outputs.frontendHostname}'
output apiHostname string = webApps.outputs.apiHostname
output frontendHostname string = webApps.outputs.frontendHostname
output logAnalyticsWorkspaceId string = logAnalytics.outputs.workspaceId
