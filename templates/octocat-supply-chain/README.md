# OctoCAT Supply Chain Management - Infrastructure as Code

This directory contains Infrastructure as Code (IaC) templates for deploying the OctoCAT Supply Chain Management application to Azure using Azure Web Apps.

## Architecture Overview

The application consists of:
- **API Backend**: Express.js REST API with SQLite persistence
- **Frontend**: React + Vite single-page application
- **Container Registry**: Azure Container Registry for hosting Docker images
- **Monitoring**: Azure Log Analytics for application monitoring

## Deployment Options

### Azure Web Apps (Recommended)
Cost-effective deployment using Azure Web Apps with containers, running on B1 SKU.

**Resources Created:**
- 2 Azure Web Apps (API and Frontend) on B1 SKU
- Azure Container Registry (Basic SKU)
- Log Analytics Workspace
- Application Insights (optional)

**Estimated Monthly Cost:** ~$13-20 USD (B1 SKU for both apps)

## Prerequisites

1. **Azure CLI**: Install from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli
2. **GitHub CLI**: Install from https://cli.github.com/ (for automated setup)
3. **Azure Subscription**: With appropriate permissions to create resources
4. **GitHub Repository**: For CI/CD integration

## Quick Start

### 1. Configure Azure Resources and GitHub Integration

Run the configuration script to set up Azure resources, service principal, and GitHub environments:

```bash
cd bicep
./configure-deployment.sh <github-org>/<github-repo>
```

This script will:
- Create Azure resource groups (staging and production)
- Create an Azure Container Registry
- Set up service principal with OIDC authentication
- Configure GitHub environments and variables
- Assign necessary role permissions

### 2. Deploy Infrastructure

For staging environment:
```bash
cd bicep
az deployment group create \
  --resource-group <staging-resource-group> \
  --template-file main.bicep \
  --parameters @parameters/staging.parameters.json
```

For production environment:
```bash
cd bicep
az deployment group create \
  --resource-group <prod-resource-group> \
  --template-file main.bicep \
  --parameters @parameters/production.parameters.json
```

### 3. Set Up CI/CD

The GitHub Actions workflows are configured to:
- Build and test on every push
- Build and push Docker images to ACR on PR and main branch
- Deploy to staging automatically
- Deploy to production with manual approval

Workflows are located in `.github/workflows/` in the application repository.

## Directory Structure

```
bicep/
├── main.bicep                      # Main orchestration template
├── modules/
│   ├── webapps.bicep              # Web Apps configuration
│   └── logAnalytics.bicep         # Log Analytics workspace
├── parameters/
│   ├── staging.parameters.json    # Staging environment parameters
│   └── production.parameters.json # Production environment parameters
└── configure-deployment.sh        # Setup script

terraform/ (alternative)
├── main.tf                        # Main configuration
├── variables.tf                   # Variable definitions
├── outputs.tf                     # Output values
├── providers.tf                   # Provider configuration
└── environments/
    ├── staging.tfvars            # Staging variables
    └── production.tfvars         # Production variables
```

## Configuration

### Environment Parameters

Update the parameter files in `parameters/` directory:

**staging.parameters.json:**
```json
{
  "environmentName": "staging",
  "appName": "octocat-supply",
  "acrName": "<your-acr-name>",
  "imageTag": "latest"
}
```

**production.parameters.json:**
```json
{
  "environmentName": "production",
  "appName": "octocat-supply",
  "acrName": "<your-acr-name>",
  "imageTag": "stable"
}
```

### Application Configuration

The following environment variables are configured for each app:

**API Web App:**
- `DB_FILE`: Path to SQLite database file (`/home/site/data/app.db`)
- `DB_ENABLE_WAL`: Enable Write-Ahead Logging for better concurrency
- `DB_FOREIGN_KEYS`: Enable foreign key constraints (default: true)
- `DB_TIMEOUT`: Database operation timeout (default: 30000ms)
- `API_CORS_ORIGINS`: Allowed CORS origins (frontend URL)
- `NODE_ENV`: Environment mode (production)

**Frontend Web App:**
- `API_HOST`: Hostname of the API service
- `API_PORT`: API port (default: 80)

## SQLite Persistence

The API uses SQLite for data persistence. In Azure Web Apps:

- Database file is stored at `/home/site/data/app.db`
- Write-Ahead Logging (WAL) is enabled for better concurrency
- Foreign key enforcement is enabled by default
- Automatic migrations run on application startup

### Backup Strategy

Implement periodic backups using:
- Azure WebJobs to copy DB file to Blob Storage
- Scheduled GitHub Actions workflow
- Manual backups via Azure CLI

## Monitoring

Application monitoring is configured through:

1. **Log Analytics Workspace**: Centralized logging for all resources
2. **Application Insights** (optional): Detailed application telemetry
3. **Container Logs**: Available through Azure Portal or CLI

### Viewing Logs

```bash
# Stream logs from API
az webapp log tail --name <api-app-name> --resource-group <resource-group>

# Stream logs from Frontend
az webapp log tail --name <frontend-app-name> --resource-group <resource-group>
```

## Security Considerations

1. **Managed Identity**: Web Apps use System Assigned Managed Identity for ACR authentication
2. **OIDC Authentication**: GitHub Actions use OIDC (no secrets stored)
3. **CORS Configuration**: Properly configured to allow only frontend domain
4. **No Public ACR**: Container registry requires authentication
5. **HTTPS Only**: Both apps enforce HTTPS connections

## Troubleshooting

### Common Issues

**1. ACR Pull Errors**
- Verify Managed Identity is enabled
- Check AcrPull role assignment
- Ensure `acrUseManagedIdentityCreds: true` is set

**2. Database Lock Errors**
- Enable WAL mode: `DB_ENABLE_WAL=true`
- Check file system permissions
- Verify persistent storage is mounted

**3. CORS Errors**
- Verify `API_CORS_ORIGINS` includes frontend URL
- Ensure URL starts with `https://`
- Check frontend is using correct API host

**4. Container Startup Failures**
- Check container logs: `az webapp log tail`
- Verify image exists in ACR
- Check environment variables are set correctly

### Debug Commands

```bash
# Check Web App status
az webapp show --name <app-name> --resource-group <resource-group>

# View container settings
az webapp config container show --name <app-name> --resource-group <resource-group>

# Restart app
az webapp restart --name <app-name> --resource-group <resource-group>

# Check role assignments
az role assignment list --assignee <managed-identity-principal-id>
```

## Cost Optimization

1. **Use B1 SKU** for development/staging (included in free Azure credits)
2. **Scale down** when not in use
3. **Use Basic ACR** tier for small projects
4. **Enable autoscaling** only when needed
5. **Monitor usage** through Azure Cost Management

## Next Steps

1. Review and customize parameter files for your environments
2. Run the configuration script to set up Azure and GitHub
3. Push code to trigger CI/CD pipeline
4. Monitor deployment through GitHub Actions
5. Verify application is running and accessible

## Support

For issues specific to:
- **Infrastructure**: Review this documentation and Azure resource logs
- **Application**: Check the main repository documentation
- **CI/CD**: Review GitHub Actions workflow logs

## References

- [Azure Web Apps Documentation](https://docs.microsoft.com/en-us/azure/app-service/)
- [Azure Container Registry](https://docs.microsoft.com/en-us/azure/container-registry/)
- [GitHub Actions for Azure](https://docs.microsoft.com/en-us/azure/developer/github/github-actions)
- [Bicep Documentation](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
