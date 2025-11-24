#!/usr/bin/env pwsh
# Setup script for Azure remote backend for Terraform state storage
# This script creates the required Azure resources for centralized state management

param(
    [Parameter(Mandatory=$false)]
    [string]$SubscriptionId = "82292e9d-a706-480d-9341-63e0bd5489a9",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "westus2",
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "rg-terraform-state",
    
    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,  # Must be globally unique, 3-24 chars, lowercase/numbers only
    
    [Parameter(Mandatory=$false)]
    [string]$ContainerName = "tfstate"
)

Write-Host "🚀 Setting up Azure Backend for Terraform State Management" -ForegroundColor Cyan
Write-Host ""

# Set subscription
Write-Host "📋 Setting Azure subscription..." -ForegroundColor Yellow
az account set --subscription $SubscriptionId
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to set subscription"
    exit 1
}
Write-Host "✅ Subscription set successfully" -ForegroundColor Green
Write-Host ""

# Create resource group
Write-Host "📦 Creating resource group for Terraform state..." -ForegroundColor Yellow
az group create `
    --name $ResourceGroupName `
    --location $Location `
    --tags "Purpose=TerraformState" "ManagedBy=Script" | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Resource group '$ResourceGroupName' created" -ForegroundColor Green
} else {
    Write-Host "⚠️  Resource group may already exist, continuing..." -ForegroundColor Yellow
}
Write-Host ""

# Create storage account
Write-Host "💾 Creating storage account..." -ForegroundColor Yellow
az storage account create `
    --name $StorageAccountName `
    --resource-group $ResourceGroupName `
    --location $Location `
    --sku Standard_LRS `
    --encryption-services blob `
    --min-tls-version TLS1_2 `
    --allow-blob-public-access false `
    --https-only true `
    --tags "Purpose=TerraformState" "ManagedBy=Script" | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Storage account '$StorageAccountName' created" -ForegroundColor Green
} else {
    Write-Host "⚠️  Storage account may already exist, continuing..." -ForegroundColor Yellow
}
Write-Host ""

# Enable soft delete and versioning
Write-Host "🔒 Enabling soft delete and versioning..." -ForegroundColor Yellow
az storage account blob-service-properties update `
    --account-name $StorageAccountName `
    --resource-group $ResourceGroupName `
    --enable-versioning true `
    --enable-delete-retention true `
    --delete-retention-days 30 | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Soft delete and versioning enabled" -ForegroundColor Green
} else {
    Write-Warning "Failed to enable soft delete/versioning"
}
Write-Host ""

# Create blob container
Write-Host "📁 Creating blob container for state files..." -ForegroundColor Yellow
az storage container create `
    --name $ContainerName `
    --account-name $StorageAccountName `
    --auth-mode login | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Container '$ContainerName' created" -ForegroundColor Green
} else {
    Write-Host "⚠️  Container may already exist, continuing..." -ForegroundColor Yellow
}
Write-Host ""

# Get current user
Write-Host "👤 Assigning permissions to current user..." -ForegroundColor Yellow
$currentUser = az ad signed-in-user show --query id -o tsv

# Assign Storage Blob Data Contributor role
$scope = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.Storage/storageAccounts/$StorageAccountName"

az role assignment create `
    --role "Storage Blob Data Contributor" `
    --assignee $currentUser `
    --scope $scope | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ RBAC permissions assigned" -ForegroundColor Green
} else {
    Write-Host "⚠️  Permission may already exist, continuing..." -ForegroundColor Yellow
}
Write-Host ""

# Create backend config file
Write-Host "📝 Creating backend configuration file..." -ForegroundColor Yellow
$backendConfig = @"
storage_account_name = "$StorageAccountName"
container_name       = "$ContainerName"
key                  = "bing-custom-search/terraform.tfstate"
resource_group_name  = "$ResourceGroupName"
"@

$backendConfig | Out-File -FilePath "backend-config.tfvars" -Encoding utf8
Write-Host "✅ Created backend-config.tfvars" -ForegroundColor Green
Write-Host ""

# Summary
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "✅ Azure Backend Setup Complete!" -ForegroundColor Green
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Configuration Details:" -ForegroundColor Yellow
Write-Host "   Resource Group: $ResourceGroupName"
Write-Host "   Storage Account: $StorageAccountName"
Write-Host "   Container: $ContainerName"
Write-Host "   Location: $Location"
Write-Host ""
Write-Host "🔧 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Uncomment the backend block in backend.tf"
Write-Host "   2. Update storage_account_name in backend.tf to: $StorageAccountName"
Write-Host "   3. Run: terraform init -migrate-state"
Write-Host "   4. Verify: az storage blob list --container-name $ContainerName --account-name $StorageAccountName --auth-mode login"
Write-Host ""
Write-Host "⚠️  Important:" -ForegroundColor Yellow
Write-Host "   - Add backend-config.tfvars to .gitignore"
Write-Host "   - Share storage account name with team members securely"
Write-Host "   - Grant 'Storage Blob Data Contributor' role to team members/service principals"
Write-Host ""
