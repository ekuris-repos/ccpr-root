# Deployment Guide - OctoCAT Supply Chain Management

This guide provides step-by-step instructions for deploying the OctoCAT Supply Chain Management application to Azure.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Initial Setup](#initial-setup)
3. [Bicep Deployment](#bicep-deployment)
4. [Terraform Deployment (Alternative)](#terraform-deployment-alternative)
5. [CI/CD with GitHub Actions](#cicd-with-github-actions)
6. [Post-Deployment Configuration](#post-deployment-configuration)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

Before you begin, ensure you have:

### Required Tools
- **Azure CLI** (version 2.40 or later)
  ```bash
  az --version
  # If not installed: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli
  ```

- **GitHub CLI** (for automated GitHub setup)
  ```bash
  gh --version
  # If not installed: https://cli.github.com/
  ```

- **Git**
  ```bash
  git --version
  ```

### For Terraform (if using)
- **Terraform** (version 1.0 or later)
  ```bash
  terraform --version
  # If not installed: https://www.terraform.io/downloads
  ```

### Azure Resources
- Azure subscription with permissions to:
  - Create resource groups
  - Create and manage Azure Web Apps
  - Create and manage Azure Container Registry
  - Create service principals
  - Assign roles

### GitHub Repository
- A GitHub repository for the application code
- Admin access to configure repository settings

## Initial Setup

### Step 1: Login to Azure

```bash
az login
```

Verify your subscription:
```bash
az account show
```

If you have multiple subscriptions, set the correct one:
```bash
az account set --subscription "<subscription-id>"
```

### Step 2: Login to GitHub CLI

```bash
gh auth login
```

Follow the prompts to authenticate.

### Step 3: Clone the Repository

```bash
git clone <your-repo-url>
cd <repo-directory>
```

## Bicep Deployment

### Automated Setup (Recommended)

The `configure-deployment.sh` script automates the entire setup process:

```bash
cd bicep
chmod +x configure-deployment.sh
./configure-deployment.sh <github-org>/<github-repo>
```

Example:
```bash
./configure-deployment.sh myorg/octocat-supply-chain
```

With custom resource group names and locations:
```bash
./configure-deployment.sh myorg/octocat-supply-chain \
  my-staging-rg \
  my-prod-rg \
  eastus2 \
  eastus2
```

This script will:
1. ✅ Create staging and production resource groups
2. ✅ Create an Azure Container Registry
3. ✅ Create a service principal with OIDC configuration
4. ✅ Configure GitHub environments (Staging and Production)
5. ✅ Set GitHub repository variables
6. ✅ Assign necessary Azure role permissions

### Manual Bicep Deployment

If you prefer manual deployment or the automated script didn't complete:

#### 1. Create Resource Groups

```bash
# Staging
az group create \
  --name octocat-supply-staging \
  --location eastus2 \
  --tags environment=staging application=OctoCAT-SupplyChain

# Production
az group create \
  --name octocat-supply-production \
  --location eastus2 \
  --tags environment=production application=OctoCAT-SupplyChain
```

#### 2. Create Azure Container Registry

```bash
az acr create \
  --resource-group octocat-supply-production \
  --name octocatsupplyacr \
  --sku Basic \
  --admin-enabled true
```

#### 3. Update Parameter Files

Edit `bicep/parameters/staging.parameters.json`:
```json
{
  "environmentName": "staging",
  "appName": "octocat-supply",
  "acrName": "octocatsupplyacr",
  "imageTag": "latest"
}
```

Edit `bicep/parameters/production.parameters.json`:
```json
{
  "environmentName": "production",
  "appName": "octocat-supply",
  "acrName": "octocatsupplyacr",
  "imageTag": "stable"
}
```

#### 4. Deploy Infrastructure

Deploy to staging:
```bash
az deployment group create \
  --resource-group octocat-supply-staging \
  --template-file bicep/main.bicep \
  --parameters @bicep/parameters/staging.parameters.json
```

Deploy to production:
```bash
az deployment group create \
  --resource-group octocat-supply-production \
  --template-file bicep/main.bicep \
  --parameters @bicep/parameters/production.parameters.json
```

## Terraform Deployment (Alternative)

### Step 1: Initialize Terraform

```bash
cd terraform
terraform init
```

### Step 2: Update Variable Files

Edit `environments/staging.tfvars` and `environments/production.tfvars` with your values.

### Step 3: Plan Deployment

For staging:
```bash
terraform plan -var-file="environments/staging.tfvars" -out=staging.tfplan
```

For production:
```bash
terraform plan -var-file="environments/production.tfvars" -out=production.tfplan
```

### Step 4: Apply Deployment

For staging:
```bash
terraform apply staging.tfplan
```

For production:
```bash
terraform apply production.tfplan
```

### Step 5: View Outputs

```bash
terraform output
```

## CI/CD with GitHub Actions

### Step 1: Copy Workflow Files

Copy the workflow files from `github-workflows/` to your repository's `.github/workflows/` directory:

```bash
# From the template directory
cp github-workflows/*.yml <your-repo>/.github/workflows/
```

### Step 2: Verify GitHub Variables

Ensure these variables are set in your repository (Settings → Secrets and variables → Actions → Variables):

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `AZURE_RESOURCE_GROUP`
- `AZURE_RESOURCE_GROUP_PROD`
- `AZURE_ACR_NAME`

If the `configure-deployment.sh` script ran successfully, these should already be set.

### Step 3: Verify GitHub Environments

Check that these environments exist (Settings → Environments):

- **Staging**: No approval required
- **Production**: Requires approval from designated reviewers

### Step 4: Trigger Deployment

Push code to trigger the workflow:

```bash
git add .
git commit -m "Add infrastructure and CI/CD"
git push origin main
```

The workflow will:
1. Build and test the code
2. Build and push Docker images
3. Deploy to Staging automatically
4. Wait for approval to deploy to Production

## Post-Deployment Configuration

### Verify Deployments

Check the API:
```bash
curl https://<api-hostname>/api/health
```

Check the Frontend:
```bash
curl https://<frontend-hostname>
```

### View Application Logs

API logs:
```bash
az webapp log tail \
  --name <api-app-name> \
  --resource-group <resource-group>
```

Frontend logs:
```bash
az webapp log tail \
  --name <frontend-app-name> \
  --resource-group <resource-group>
```

### Configure Custom Domain (Optional)

1. Add custom domain to Web App:
```bash
az webapp config hostname add \
  --webapp-name <app-name> \
  --resource-group <resource-group> \
  --hostname <custom-domain>
```

2. Configure SSL certificate:
```bash
az webapp config ssl bind \
  --name <app-name> \
  --resource-group <resource-group> \
  --certificate-thumbprint <thumbprint> \
  --ssl-type SNI
```

### Set Up Monitoring Alerts

Create alerts for critical metrics:

```bash
az monitor metrics alert create \
  --name "High CPU Alert" \
  --resource-group <resource-group> \
  --scopes <webapp-resource-id> \
  --condition "avg Percentage CPU > 80" \
  --window-size 5m \
  --evaluation-frequency 1m
```

## Troubleshooting

### Issue: ACR Pull Errors

**Symptom**: Web App cannot pull images from ACR

**Solution**:
1. Verify Managed Identity is enabled:
```bash
az webapp identity show --name <app-name> --resource-group <resource-group>
```

2. Check role assignments:
```bash
az role assignment list --assignee <principal-id> --scope <acr-resource-id>
```

3. Ensure `acrUseManagedIdentityCreds` is set to true in the Bicep template

### Issue: Database Lock Errors

**Symptom**: SQLite database lock errors in logs

**Solution**:
1. Enable WAL mode by setting environment variable:
```bash
az webapp config appsettings set \
  --name <api-app-name> \
  --resource-group <resource-group> \
  --settings DB_ENABLE_WAL=true
```

2. Restart the app:
```bash
az webapp restart --name <api-app-name> --resource-group <resource-group>
```

### Issue: CORS Errors

**Symptom**: Frontend cannot access API due to CORS

**Solution**:
1. Verify `API_CORS_ORIGINS` includes the frontend URL (with `https://`)
2. Update the environment variable:
```bash
az webapp config appsettings set \
  --name <api-app-name> \
  --resource-group <resource-group> \
  --settings API_CORS_ORIGINS="https://<frontend-hostname>"
```

### Issue: Container Won't Start

**Symptom**: Container fails to start or keeps restarting

**Solution**:
1. Check container logs:
```bash
az webapp log tail --name <app-name> --resource-group <resource-group>
```

2. Verify image exists in ACR:
```bash
az acr repository show-tags --name <acr-name> --repository octocat-api
```

3. Check environment variables are correctly set:
```bash
az webapp config appsettings list --name <app-name> --resource-group <resource-group>
```

### Issue: GitHub Actions Workflow Fails

**Symptom**: Deployment workflow fails with authentication errors

**Solution**:
1. Verify OIDC federated credentials exist:
```bash
az ad app federated-credential list --id <client-id>
```

2. Check GitHub variables are set correctly
3. Ensure service principal has necessary permissions:
```bash
az role assignment list --assignee <client-id>
```

## Backup and Recovery

### Backup SQLite Database

Create a backup script or WebJob:

```bash
# Manual backup
az webapp ssh --name <api-app-name> --resource-group <resource-group>
cd /home/site/data
cp app.db app.db.backup
# Copy to blob storage or download
```

### Restore Database

```bash
az webapp ssh --name <api-app-name> --resource-group <resource-group>
cd /home/site/data
cp app.db.backup app.db
# Restart app
```

## Cost Management

### Monitor Costs

```bash
az consumption usage list \
  --start-date 2024-01-01 \
  --end-date 2024-01-31
```

### Scale Down During Off-Hours

```bash
az webapp update \
  --name <app-name> \
  --resource-group <resource-group> \
  --number-of-workers 0
```

### Delete Resources When Not Needed

```bash
az group delete --name <resource-group> --yes --no-wait
```

## Next Steps

1. ✅ Verify all services are running
2. ✅ Configure monitoring alerts
3. ✅ Set up automated backups
4. ✅ Configure custom domains (if needed)
5. ✅ Review security settings
6. ✅ Test disaster recovery procedures

## Support and Resources

- [Azure Web Apps Documentation](https://docs.microsoft.com/en-us/azure/app-service/)
- [Azure Container Registry](https://docs.microsoft.com/en-us/azure/container-registry/)
- [GitHub Actions for Azure](https://docs.microsoft.com/en-us/azure/developer/github/github-actions)
- [Bicep Documentation](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

For application-specific issues, refer to the main repository documentation.
