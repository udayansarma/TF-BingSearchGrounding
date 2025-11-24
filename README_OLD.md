# Grounding with Bing Custom Search - Terraform Configuration

This Terraform configuration creates and configures a **Grounding with Bing Custom Search** resource for use with **Azure AI Foundry** agents.

## Overview

Grounding with Bing Custom Search allows your Azure AI Agents to search within a configurable set of public web domains. This enables agents to access real-time web data while limiting results to specific domains and subdomains.

## Prerequisites

1. **Azure Subscription** with appropriate permissions (Contributor or Owner role)
2. **Terraform** installed (version >= 1.0)
   - Check installation: `terraform version`
   - Install if needed: `winget install Hashicorp.Terraform`
3. **Azure CLI** installed and authenticated
   - Install: `winget install Microsoft.AzureCLI`
   - Login: `az login`
4. **Microsoft.Bing Resource Provider** registered in your subscription

## Important Compliance Notes

⚠️ **Before deployment, be aware:**

1. **Costs**: Using Grounding with Bing Custom Search incurs costs. See [pricing details](https://www.microsoft.com/en-us/bing/apis/grounding-pricing).
2. **Data Boundaries**: Customer data is transferred outside the Azure compliance boundary to the Grounding with Bing Custom Search service.
3. **Terms of Use**: By deploying this resource, you agree to the [Grounding with Bing Terms of Use](https://www.microsoft.com/bing/apis/grounding-legal).
4. **Compliance**: This service may not meet the same compliance standards as Azure AI Foundry services.

## Architecture

This configuration creates:

- **Resource Group**: Container for all resources
- **Bing Custom Search Resource**: Grounding with Bing Custom Search (Cognitive Services account)
- **Resource Provider Registration**: Automatically registers Microsoft.Bing provider

## Configuration Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `resource_group_name` | Name of the resource group | `rg-bing-custom-search` | No |
| `location` | Azure region | `eastus` | No |
| `bing_custom_search_name` | Name of the Bing resource | `bing-custom-search` | No |
| `bing_sku_name` | SKU tier | `S1` | No |
| `configuration_name` | Config instance name | `default-config` | No |
| `allowed_domains` | List of allowed domains | `[]` | No |
| `blocked_domains` | List of blocked domains | `[]` | No |
| `include_subpages` | Include subpages | `true` | No |
| `tags` | Resource tags | See variables.tf | No |

## Deployment Steps

### 1. Clone or Download

```powershell
cd c:\Users\udsarm\source\repos\TF-BingSearchGrounding
```

### 2. Initialize Terraform

```powershell
terraform init -upgrade
```

This downloads the required Azure provider plugins.

### 3. Review Configuration (Optional)

Create a `terraform.tfvars` file to customize variables:

```hcl
resource_group_name     = "rg-my-custom-search"
location                = "eastus"
bing_custom_search_name = "my-bing-search"
allowed_domains         = ["https://learn.microsoft.com", "https://docs.microsoft.com"]
blocked_domains         = []
include_subpages        = true

tags = {
  Environment = "Production"
  Project     = "AI-Agents"
  ManagedBy   = "Terraform"
}
```

### 4. Validate Configuration

```powershell
terraform validate
```

This checks the configuration for syntax errors.

### 5. Plan Deployment

```powershell
terraform plan -out main.tfplan
```

Review the execution plan to verify what resources will be created.

### 6. Apply Configuration

```powershell
terraform apply -auto-approve
```

This creates the resources in Azure.

### 7. View Outputs

```powershell
terraform output
```

To view sensitive outputs (access keys):

```powershell
terraform output bing_custom_search_primary_key
```

## Post-Deployment Configuration

After Terraform deployment, you must manually configure the Bing Custom Search instance:

### Via Azure Portal

1. Navigate to [Azure Portal](https://portal.azure.com)
2. Go to the created resource group
3. Select the Bing Custom Search resource
4. In the left menu: **Resource Management** → **Configurations**
5. Click **Create a new configuration**
6. Configure:
   - **Configuration Name**: Enter a meaningful name
   - **Allowed Domains**: Add domains to search (e.g., `https://learn.microsoft.com`)
   - **Blocked Domains**: Add domains to exclude (optional)
   - **Include Subpages**: Check to include content below domain paths
   - **Ranking**: Adjust if needed
7. Click **Save**

### Important Configuration Notes

- Only public, Bing-indexed domains will return results
- For allowed domains with subpages, use at most 2 levels (e.g., `www.example.com/products/`)
- You can create multiple configuration instances for different use cases

## Connecting to Azure AI Foundry

Once configured, connect the resource to your Azure AI Agent:

1. Open [Azure AI Foundry Portal](https://ai.azure.com)
2. Navigate to your **Agent** → **Setup** pane
3. Scroll to **Knowledge** → Click **Add**
4. Select **Grounding with Bing Custom Search**
5. Choose:
   - **Create new connection**: Select your deployed resource
   - **Use existing connection**: If already configured
6. Select the **configuration instance name** you created
7. Click **Save**

Your agent can now use Bing Custom Search for grounding!

## Usage Example

After connecting to an agent, queries like:

- "What are the latest updates on Azure AI?"
- "Find information about Terraform on Microsoft Learn"

Will search only within your configured domains.

## Outputs

| Output | Description |
|--------|-------------|
| `resource_group_name` | Resource group name |
| `bing_custom_search_name` | Bing resource name |
| `bing_custom_search_id` | Full resource ID |
| `bing_custom_search_endpoint` | API endpoint URL |
| `bing_custom_search_primary_key` | Primary access key (sensitive) |
| `azure_portal_url` | Direct link to resource |

## Clean Up

To destroy all resources:

```powershell
terraform plan -destroy -out main.destroy.tfplan
terraform apply main.destroy.tfplan
```

## Security Best Practices

1. **Never commit** `terraform.tfstate` or `.tfvars` files with sensitive data to source control
2. **Use Key Vault** for storing access keys in production
3. **Implement RBAC** with least privilege access
4. **Enable logging** and monitoring for the resource
5. **Rotate keys** regularly using Azure portal or CLI

## Troubleshooting

### Error: Resource Provider Not Registered

If you see an error about `Microsoft.Bing` not being registered:

```powershell
az provider register --namespace 'Microsoft.Bing'
az provider show --namespace 'Microsoft.Bing' --query "registrationState"
```

Wait until the state shows "Registered".

### Error: Insufficient Permissions

Ensure you have **Contributor** or **Owner** role on the subscription/resource group.

### Configuration Not Showing in Portal

After creating the resource, it may take a few minutes for the configuration UI to be available in the portal.

## Additional Resources

- [Grounding with Bing Custom Search Documentation](https://learn.microsoft.com/en-us/azure/ai-foundry/agents/how-to/tools/bing-custom-search)
- [Azure AI Foundry Agents Quickstart](https://learn.microsoft.com/en-us/azure/ai-foundry/agents/quickstart)
- [Grounding with Bing Terms of Use](https://www.microsoft.com/bing/apis/grounding-legal)
- [Terraform Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

## Support

For issues with:
- **Terraform**: Check [Terraform Azure Provider Issues](https://github.com/hashicorp/terraform-provider-azurerm/issues)
- **Bing Custom Search**: Contact Azure Support
- **Azure AI Foundry**: Visit [Microsoft Learn](https://learn.microsoft.com/en-us/azure/ai-foundry/)

## License

This Terraform configuration is provided as-is for demonstration purposes. Use of Azure resources is subject to Azure terms and conditions.
