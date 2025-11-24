output "resource_group_name" {
  value       = azurerm_resource_group.rg.name
  description = "Name of the resource group"
}

output "resource_group_location" {
  value       = azurerm_resource_group.rg.location
  description = "Location of the resource group"
}

output "bing_grounding_custom_search_name" {
  value       = azapi_resource.bing_grounding_custom_search.name
  description = "Name of the Grounding with Bing Custom Search resource"
}

output "bing_grounding_custom_search_id" {
  value       = azapi_resource.bing_grounding_custom_search.id
  description = "Resource ID of the Grounding with Bing Custom Search resource"
}

output "custom_search_configuration_id" {
  value       = azapi_resource.custom_search_configuration.id
  description = "Resource ID of the Custom Search Configuration"
}

output "custom_search_configuration_name" {
  value       = azapi_resource.custom_search_configuration.name
  description = "Name of the Custom Search Configuration"
}

# Standard Grounding Search outputs commented out - resource not deployed
# output "bing_grounding_search_name" {
#   value       = azapi_resource.bing_grounding_search.name
#   description = "Name of the Grounding with Bing Search resource"
# }
#
# output "bing_grounding_search_id" {
#   value       = azapi_resource.bing_grounding_search.id
#   description = "Resource ID of the Grounding with Bing Search resource"
# }
#
# output "azure_portal_grounding_search_url" {
#   value       = "https://portal.azure.com/#@/resource${azapi_resource.bing_grounding_search.id}"
#   description = "Direct link to the Grounding with Bing Search resource in Azure Portal"
# }

output "azure_portal_grounding_custom_search_url" {
  value       = "https://portal.azure.com/#@/resource${azapi_resource.bing_grounding_custom_search.id}"
  description = "Direct link to the Grounding with Bing Custom Search resource in Azure Portal"
}
