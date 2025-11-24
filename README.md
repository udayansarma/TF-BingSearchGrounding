# Grounding with Bing Custom Search for Azure AI Foundry - Terraform Template

> **SAMPLE CODE NOTICE**: This is a sample template provided by Microsoft for demonstration and educational purposes. Use at your own discretion. See [LICENSE](LICENSE) for terms.

✅ **Fully automated deployment** with configuration included!

This Terraform template deploys **Grounding with Bing Custom Search** with automated configuration - ready to use immediately with Azure AI Foundry agents. No manual portal configuration needed.

> **✅ ACTIVE SERVICE**: Uses the **2025-05-01-preview API** for active Grounding with Bing Custom Search.  
> **✅ FULLY AUTOMATED**: Includes custom search configuration with allowed/blocked domains.  
> **❌ NOT INCLUDED**: Standard Grounding with Bing Search (kind not yet supported in API).

## What Gets Deployed

This template creates a complete, ready-to-use setup:

### 1. Bing Custom Search Account (`Microsoft.Bing/accounts`)
- **Kind**: `Bing.GroundingCustomSearch`
- **SKU**: G2 (required for Custom Search)
- **Location**: global (only valid location for Bing resources)
- **Purpose**: Domain-restricted search for Azure AI agents

### 2. Custom Search Configuration (`Microsoft.Bing/accounts/customSearchConfigurations`)
- **Default Config**: `default-config` 
- **Allowed Domains**: `learn.microsoft.com`, `azure.microsoft.com` (configurable)
- **Blocked Domains**: None (configurable)
- **Auto-configured**: `includeSubPages: true`, `boostLevel: Default`

**Current Deployment Status**:
- ✅ Account: `bing-grounding-custom-pm7aq1`
- ✅ Configuration: `default-config`
- ✅ Ready to connect to Azure AI Foundry agents

## Key Differences from Classic Bing APIs

| Aspect | Classic Bing Custom Search API (RETIRED) | Grounding with Bing Search/Custom Search (ACTIVE) |
|--------|------------------------------------------|--------------------------------------------------|
| **Status** | ❌ Retired (no new deployments) | ✅ Active and supported |
| **API Version** | 2020-06-10 | 2025-05-01-preview |
| **Resource Kind** | `Bing.CustomSearch` | `BingGroundingSearch`, `BingGroundingCustomSearch` |
| **Location** | Specific regions (failed) | `global` only |
| **Primary Use** | Direct API calls | Azure AI Foundry agent integration |
| **Resource Type** | `Microsoft.Bing/accounts` | `Microsoft.Bing/accounts` (different kind) |

## Prerequisites

1. **Azure Subscription** with Contributor or Owner role
2. **Terraform** >= 1.0
   ```powershell
   terraform version
   # Install if needed: winget install Hashicorp.Terraform
   ```
3. **Azure CLI** installed and authenticated
   ```powershell
   az login
   az account set --subscription "YOUR_SUBSCRIPTION_ID"
   ```
4. **Microsoft.Bing Resource Provider** registered
   ```powershell
   az provider register --namespace Microsoft.Bing
   az provider show --namespace Microsoft.Bing --query "registrationState"
   ```

## Important Compliance Notes

⚠️ **Before deployment, understand:**

1. **Costs**: Grounding with Bing services incur per-transaction costs. See [pricing](https://www.microsoft.com/en-us/bing/apis/grounding-pricing).
2. **Data Transfer**: Customer data transfers outside Azure compliance boundary to Bing services.
3. **Terms of Use**: You agree to [Grounding with Bing Terms](https://www.microsoft.com/bing/apis/grounding-legal) by deploying.
4. **Compliance**: Different compliance standards than core Azure AI Foundry services.

## Quick Start

### 1. Clone and Navigate
```powershell
cd C:\Users\udsarm\source\repos\TF-BingSearchGrounding
```

### 2. Initialize Terraform
```powershell
terraform init
```

### 3. Review Configuration
Edit `terraform.tfvars` (or create from example):
```hcl
resource_group_name               = "rg-bing-grounding"
location                          = "eastus"
bing_grounding_search_name        = "my-bing-search"
bing_grounding_custom_search_name = "my-bing-custom"
allowed_domains                   = ["microsoft.com", "azure.com"]
```

### 4. Validate
```powershell
terraform validate
```

### 5. Plan
```powershell
terraform plan
```

### 6. Deploy
```powershell
terraform apply -auto-approve
```

## Configuration Examples

The template automatically creates a custom search configuration. Customize domains via variables:

### Example 1: Microsoft Docs Only (Default)

```hcl
allowed_domains = [
  "https://learn.microsoft.com",
  "https://azure.microsoft.com"
]
blocked_domains = []
```

### Example 2: E-commerce Support

```hcl
allowed_domains = [
  "https://support.mystore.com",
  "https://docs.mystore.com",
  "https://help.mystore.com"
]
blocked_domains = [
  "https://competitor.com"
]
```

### Example 3: Knowledge Base

```hcl
allowed_domains = [
  "https://wiki.internal.com"
]
blocked_domains = []
```

## Domain Structure

Domains are automatically configured as objects with:

- **domain**: The URL (e.g., `https://learn.microsoft.com`)
- **includeSubPages**: Automatically set to `true`
- **boostLevel**: Automatically set to `Default`

You only need to provide the domain URLs in `allowed_domains` and `blocked_domains` variables.

## Connecting to Azure AI Foundry Agents

After deployment, connect to your AI Foundry agent in the portal:

1. Go to [Azure AI Foundry](https://ai.azure.com)
2. Open your AI Project → Agents
3. Create or edit an agent
4. Add **Grounding with Bing Custom Search** tool
5. Select Resource: `bing-grounding-custom-pm7aq1`
6. Select Configuration: `default-config`
7. Test your agent!

### Python SDK Example

```python
from azure.ai.agents import AgentsClient
from azure.identity import DefaultAzureCredential

client = AgentsClient(
    endpoint="<your-foundry-endpoint>",
    credential=DefaultAzureCredential()
)

agent = client.agents.create(
    model="gpt-4",
    name="Custom Domain Search Agent",
    instructions="Answer using only Microsoft Learn documentation.",
    tools=[{
        "type": "bing_grounding_custom_search",
        "bing_grounding_custom_search": {
            "connection_id": "/subscriptions/<sub-id>/resourceGroups/rg-bing-custom-search/providers/Microsoft.Bing/accounts/bing-grounding-custom-pm7aq1",
            "configuration_id": "default-config"
        }
    }]
)
```

## Outputs

After deployment, Terraform provides:

| Output | Description |
|--------|-------------|
| `bing_grounding_custom_search_id` | Full resource ID for agent connections |
| `bing_grounding_custom_search_name` | Account name |
| `custom_search_configuration_id` | Configuration resource ID |
| `custom_search_configuration_name` | Configuration name (default-config) |
| `azure_portal_grounding_custom_search_url` | Direct portal link |
| `configuration_instructions` | Complete setup guide |

View outputs:

```powershell
terraform output configuration_instructions
```

## Variables Reference

| Variable | Default | Description |
|----------|---------|-------------|
| `resource_group_name` | `rg-bing-custom-search` | Resource group name |
| `location` | `westus2` | Resource group location |
| `bing_grounding_custom_search_name` | `bing-grounding-custom-{random}` | Account name |
| `configuration_name` | `default-config` | Configuration instance name |
| `allowed_domains` | `[learn.microsoft.com, azure.microsoft.com]` | Allowed search domains |
| `blocked_domains` | `[]` | Excluded domains |
| `bing_sku_name` | `G2` | SKU (must be G2) |
| `tags` | `{}` | Resource tags |

## Important Technical Details

### SKU Requirements

⚠️ **Must use G2 SKU** for Custom Search. S1/S0 do not work despite portal suggestions.

```hcl
# In main.tf - hardcoded to G2
sku = { name = "G2" }
```

### Location Constraint

⚠️ **Must use "global"** location for Bing resources. Regional deployments fail.

```hcl
location = "global"  # Only valid value
```

### Domain Object Structure

Domains are transformed into objects automatically:

```hcl
# You provide:
allowed_domains = ["https://learn.microsoft.com"]

# Template transforms to:
{
  domain = "https://learn.microsoft.com"
  boostLevel = "Default"          # Auto-configured by API
  includeSubPages = true          # Auto-configured by API
}
```

## Troubleshooting

### Deployment Failures

**SKU Error**: "The specified sku name is not valid"

Solution: Must use G2 SKU for Custom Search (hardcoded in template).

**Kind Error**: "Invalid kind 'Bing.GroundingSearch'"

Solution: Only `Bing.GroundingCustomSearch` is supported in current API version.

**Domain Structure Error**: "Expected type object but found type string"

Solution: Template automatically transforms domain strings to objects. Ensure you're using the latest version.

### Configuration Issues

**Provider Not Registered**:

```powershell
az provider register --namespace Microsoft.Bing
az provider show --namespace Microsoft.Bing --query "registrationState"
```

**Location Error**:

Bing resources must use `location = "global"` (already configured in template).

### Verification

Check deployed configuration:

```powershell
# Get configuration details
az rest --method GET \
  --url "https://management.azure.com$(terraform output -raw custom_search_configuration_id)?api-version=2025-05-01-preview"
```

## Cleanup

Remove all resources:

```powershell
terraform destroy -auto-approve
```

## Additional Resources

- [Grounding with Bing Custom Search Documentation](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/tools/bing-custom-search)
- [Azure AI Foundry Documentation](https://learn.microsoft.com/azure/ai-foundry/)
- [Grounding with Bing Pricing](https://www.microsoft.com/bing/apis/grounding-pricing)
- [Grounding with Bing Terms of Use](https://www.microsoft.com/bing/apis/grounding-legal)
- [Terraform AzAPI Provider](https://registry.terraform.io/providers/Azure/azapi/latest/docs)

## Technical Notes

- **API Version**: 2025-05-01-preview (latest)
- **Resource Type**: Microsoft.Bing/accounts@2025-05-01-preview
- **Configuration Type**: Microsoft.Bing/accounts/customSearchConfigurations@2025-05-01-preview
- **SKU**: G2 (required - S1/S0 not supported)
- **Schema Validation**: Disabled (required for preview API)

## Support

For issues:

- **Template**: Open an issue in this repository
- **Azure AI Foundry**: [Azure Support](https://azure.microsoft.com/support/)
- **Grounding with Bing**: [Microsoft Support](https://support.microsoft.com/)

---

**Status**: ✅ Deployed and Working  
**Account**: `bing-grounding-custom-pm7aq1`  
**Configuration**: `default-config`  
**Last Updated**: January 2025
