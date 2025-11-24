# Quick Start Guide

## 🚀 Deploy in 5 Minutes

### Step 1: Prerequisites Check
```powershell
# Check Terraform installation
terraform version

# Check Azure CLI installation and login
az --version
az login
```

### Step 2: Navigate to Project
```powershell
cd c:\Users\udsarm\source\repos\TF-BingSearchGrounding
```

### Step 3: Initialize Terraform
```powershell
terraform init -upgrade
```

### Step 4: Validate Configuration
```powershell
terraform validate
```

### Step 5: Deploy Resources
```powershell
# Plan deployment
terraform plan -out main.tfplan

# Apply deployment
terraform apply -auto-approve
```

### Step 6: Get Resource Details
```powershell
# View all outputs
terraform output

# Get resource name
terraform output bing_custom_search_name

# Get access key (sensitive)
terraform output bing_custom_search_primary_key
```

### Step 7: Configure in Azure Portal
1. Copy the Azure Portal URL from outputs
2. Navigate to **Resource Management** → **Configurations**
3. Create a new configuration instance
4. Add your allowed domains
5. Save configuration

### Step 8: Connect to Azure AI Foundry
1. Go to https://ai.azure.com
2. Navigate to your Agent → Knowledge → Add
3. Select **Grounding with Bing Custom Search**
4. Choose your deployed resource
5. Select your configuration instance
6. Save and start using!

## ⚡ Quick Cleanup
```powershell
terraform destroy -auto-approve
```

## 📝 Customization (Optional)

Create a `terraform.tfvars` file:

```hcl
resource_group_name = "my-custom-rg"
location            = "eastus"
allowed_domains     = ["https://learn.microsoft.com"]
```

Then deploy:
```powershell
terraform apply -auto-approve
```

## 🔍 Verify Deployment

```powershell
# Check resource group
az group show --name rg-bing-custom-search

# List resources in the group
az resource list --resource-group rg-bing-custom-search --output table
```

## 🆘 Troubleshooting

**Provider not registered?**
```powershell
az provider register --namespace 'Microsoft.Bing'
az provider show --namespace 'Microsoft.Bing'
```

**Need to see the plan again?**
```powershell
terraform plan
```

**Want to see current state?**
```powershell
terraform show
```

For detailed instructions, see [README.md](README.md)
