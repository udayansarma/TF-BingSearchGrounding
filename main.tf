# Random suffix for unique resource names
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Grounding with Bing Search/Custom Search Resources for Azure AI Foundry
# Note: This resource type requires the Microsoft.Bing provider to be registered in your subscription
# Register it using: az provider register --namespace 'Microsoft.Bing'
# The provider is already registered, so we don't manage it with Terraform

# NOTE: Grounding with Bing Search (standard web search) uses the same account type
# as Custom Search but configured differently. For now, only deploying Custom Search.
# Standard search: kind = "Bing.GroundingSearch" is not currently supported in API
# 
# resource "azapi_resource" "bing_grounding_search" {
#   type      = "Microsoft.Bing/accounts@2025-05-01-preview"
#   name      = "${var.bing_grounding_search_name}-${random_string.suffix.result}"
#   location  = "global"
#   parent_id = azurerm_resource_group.rg.id
# 
#   body = {
#     sku = {
#       name = "G2"
#     }
#     kind = "Bing.GroundingSearch"
#   }
# 
#   schema_validation_enabled = false
#   tags = var.tags
#   response_export_values = ["properties.endpoint"]
# }

# Grounding with Bing Custom Search Account (Custom Domain Search)
# Use this for domain-restricted search in Azure AI Foundry agents
resource "azapi_resource" "bing_grounding_custom_search" {
  type      = "Microsoft.Bing/accounts@2025-05-01-preview"
  name      = "${var.bing_grounding_custom_search_name}-${random_string.suffix.result}"
  location  = "global"
  parent_id = azurerm_resource_group.rg.id

  body = {
    sku = {
      name = "G2"  # Custom Search requires G2 SKU
    }
    kind = "Bing.GroundingCustomSearch"
  }

  # Microsoft.Bing types aren't in AzAPI's local schema yet
  schema_validation_enabled = false

  tags = var.tags

  response_export_values = ["properties.endpoint"]
}

# Custom Search Configuration (child resource under the account)
# This configuration defines which domains to search and how to rank results
resource "azapi_resource" "custom_search_configuration" {
  type      = "Microsoft.Bing/accounts/customSearchConfigurations@2025-05-01-preview"
  name      = var.configuration_name
  parent_id = azapi_resource.bing_grounding_custom_search.id

  body = {
    properties = {
      allowedDomains = [
        for domain in var.allowed_domains : {
          domain = domain
        }
      ]
      blockedDomains = [
        for domain in var.blocked_domains : {
          domain = domain
        }
      ]
    }
  }

  # Microsoft.Bing types aren't in AzAPI's local schema yet
  schema_validation_enabled = false

  depends_on = [azapi_resource.bing_grounding_custom_search]
}
# 5. Configure ranking and subpage settings
# 6. Save the configuration

# Output configuration instructions
output "configuration_instructions" {
  value       = <<-EOT
    ✅ Grounding with Bing Custom Search has been successfully configured!
    
    Resource Details:
    - Account: ${azapi_resource.bing_grounding_custom_search.name}
    - Configuration: ${azapi_resource.custom_search_configuration.name}
    - Allowed Domains: ${join(", ", var.allowed_domains)}
    - Blocked Domains: ${length(var.blocked_domains) > 0 ? join(", ", var.blocked_domains) : "None"}
    
    Next Steps:
    
    1. Connect to Azure AI Foundry Agent:
       - Navigate to your AI Project at https://ai.azure.com
       - Go to your Agent's setup page
       - Scroll to "Knowledge" section and click "Add"
       - Select "Grounding with Bing Custom Search"
       - Choose resource: ${azapi_resource.bing_grounding_custom_search.name}
       - Select configuration: ${azapi_resource.custom_search_configuration.name}
       - Save and start chatting!
    
    2. Test your grounding:
       - Ask questions about topics from: ${join(", ", var.allowed_domains)}
       - Verify citations are limited to configured domains
       - Check that responses include source links
    
    3. View in Azure Portal:
       ${azapi_resource.bing_grounding_custom_search.id}
  EOT
  description = "Instructions for using the configured Grounding with Bing Custom Search"
}
