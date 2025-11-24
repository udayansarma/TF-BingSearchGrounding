# ⚠️ Important: Grounding with Bing Custom Search Creation Limitation

## Current Status

**Grounding with Bing Custom Search resources cannot currently be created via Terraform's `azurerm` provider** due to the following reasons:

1. The `Bing.CustomSearch` kind is not supported by `azurerm_cognitive_account`
2. The resource uses the `Microsoft.Bing` provider (not `Microsoft.CognitiveServices`)
3. Azure Terraform provider has not yet added support for this resource type

## What This Terraform Configuration Does

✅ **Successfully Creates:**
- Resource Group (`rg-bing-custom-search`)
- Microsoft.Bing provider registration (prerequisite)
- Infrastructure foundation

❌ **Cannot Create (Yet):**
- Grounding with Bing Custom Search resource itself

## Recommended Approach

### Option 1: Azure Portal (Recommended)

1. **Use Terraform for Infrastructure**:
   ```powershell
   # Creates resource group and registers provider
   terraform apply -auto-approve
   ```

2. **Create Bing Resource via Portal**:
   - Navigate to: https://portal.azure.com/#create/Microsoft.BingGroundingCustomSearch
   - Select Resource Group: `rg-bing-custom-search` (created by Terraform)
   - Fill in resource details:
     - Name: `bing-custom-search-pm7aq1`
     - Region: `West US 2`
     - Pricing tier: `S1`
   - Click "Review + Create"

3. **Configure Custom Search**:
   - Go to resource → Resource Management → Configurations
   - Create configuration instance
   - Add allowed/blocked domains

### Option 2: Azure CLI

```powershell
# After running terraform apply
az resource create \
  --resource-group rg-bing-custom-search \
  --name bing-custom-search-pm7aq1 \
  --resource-type Microsoft.Bing/accounts \
  --properties '{
    "properties": {
      "sku": {
        "name": "S1"
      }
    }
  }' \
  --location westus2
```

### Option 3: Azure Resource Manager (ARM) Template

Create an ARM template and deploy it:

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "resources": [
    {
      "type": "Microsoft.Bing/accounts",
      "apiVersion": "2020-06-10",
      "name": "bing-custom-search-pm7aq1",
      "location": "westus2",
      "sku": {
        "name": "S1"
      },
      "kind": "BingCustomSearch",
      "properties": {}
    }
  ]
}
```

Deploy:
```powershell
az deployment group create \
  --resource-group rg-bing-custom-search \
  --template-file bing-custom-search.json
```

## Future Terraform Support

Microsoft may add support in future versions of the AzureRM provider. Monitor:
- [Azure Provider GitHub](https://github.com/hashicorp/terraform-provider-azurerm/issues)
- Azure Provider changelog

## What You Can Do Now

1. **Run the Terraform configuration**:
   ```powershell
   terraform init
   terraform apply -auto-approve
   ```
   This creates the resource group and registers the provider.

2. **Create the Bing resource manually** using one of the options above

3. **Import into Terraform state** (optional):
   ```powershell
   # If/when provider support is added
   terraform import azurerm_bing_account.bing_custom_search /subscriptions/.../resourceGroups/rg-bing-custom-search/providers/Microsoft.Bing/accounts/bing-custom-search-pm7aq1
   ```

## Summary

This Terraform project provides:
- ✅ Resource group creation
- ✅ Provider registration  
- ✅ Infrastructure as code foundation
- ✅ Documentation and examples
- ⚠️  Requires manual Bing resource creation (Portal/CLI/ARM)

The Terraform configuration is still valuable for managing the infrastructure foundation and can be extended once provider support is added.

## Direct Link

**Create Bing Custom Search**: https://portal.azure.com/#create/Microsoft.BingGroundingCustomSearch

Select `rg-bing-custom-search` as the resource group.
