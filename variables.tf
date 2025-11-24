variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "rg-bing-custom-search"
}

variable "location" {
  description = "Azure region for resource group (use westus2 for Bing Custom Search compatibility)"
  type        = string
  default     = "westus2"
}

variable "bing_location" {
  description = "Azure region for Bing Grounding resources (must be 'global' for Grounding with Bing Search/Custom Search)"
  type        = string
  default     = "global"
}

variable "bing_grounding_search_name" {
  description = "Name of the Grounding with Bing Search resource (standard web search for AI Foundry agents)"
  type        = string
  default     = "bing-grounding-search"
}

variable "bing_grounding_custom_search_name" {
  description = "Name of the Grounding with Bing Custom Search resource (custom domain search for AI Foundry agents)"
  type        = string
  default     = "bing-grounding-custom"
}

variable "bing_sku_name" {
  description = "SKU name for Bing Custom Search resource"
  type        = string
  default     = "S1"
  validation {
    condition     = contains(["S1"], var.bing_sku_name)
    error_message = "SKU name must be S1 for Grounding with Bing Custom Search."
  }
}

variable "configuration_name" {
  description = "Name of the custom search configuration instance"
  type        = string
  default     = "default-config"
}

variable "allowed_domains" {
  description = "List of allowed domains to search against (e.g., https://www.microsoft.com, https://learn.microsoft.com)"
  type        = list(string)
  default     = [
    "https://learn.microsoft.com",
    "https://azure.microsoft.com"
  ]
}

variable "blocked_domains" {
  description = "List of blocked domains to exclude from search"
  type        = list(string)
  default     = []
}

variable "include_subpages" {
  description = "Whether to include subpages in search results"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "Development"
    ManagedBy   = "Terraform"
    Purpose     = "BingCustomSearchGrounding"
  }
}
