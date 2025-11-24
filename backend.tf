# Terraform Backend Configuration for Remote State Storage
# Best Practice: Store Terraform state in Azure Storage Account for:
# - Team collaboration
# - State locking to prevent concurrent modifications
# - State versioning and backup
# - Secure storage with encryption

# Uncomment and configure the backend block below after creating the storage account

# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-terraform-state"
#     storage_account_name = "sttfstateyourorg001"  # Must be globally unique
#     container_name       = "tfstate"
#     key                  = "bing-custom-search/terraform.tfstate"
#     
#     # Optional: Enable state locking and encryption
#     use_azuread_auth     = true  # Use Azure AD authentication (recommended)
#     # Or use access key:
#     # access_key           = "your-storage-account-key"
#   }
# }

# Setup Instructions:
# 
# 1. Create a resource group for Terraform state:
#    az group create --name rg-terraform-state --location westus2
#
# 2. Create a storage account (name must be globally unique, 3-24 chars, lowercase/numbers only):
#    az storage account create \
#      --name sttfstateyourorg001 \
#      --resource-group rg-terraform-state \
#      --location westus2 \
#      --sku Standard_LRS \
#      --encryption-services blob \
#      --min-tls-version TLS1_2 \
#      --allow-blob-public-access false
#
# 3. Create a container for state files:
#    az storage container create \
#      --name tfstate \
#      --account-name sttfstateyourorg001 \
#      --auth-mode login
#
# 4. Assign RBAC permissions (replace with your user/group/service principal):
#    # For yourself:
#    az role assignment create \
#      --role "Storage Blob Data Contributor" \
#      --assignee <your-user-email-or-object-id> \
#      --scope /subscriptions/<subscription-id>/resourceGroups/rg-terraform-state/providers/Microsoft.Storage/storageAccounts/sttfstateyourorg001
#    
#    # For service principal (CI/CD):
#    az role assignment create \
#      --role "Storage Blob Data Contributor" \
#      --assignee <service-principal-id> \
#      --scope /subscriptions/<subscription-id>/resourceGroups/rg-terraform-state/providers/Microsoft.Storage/storageAccounts/sttfstateyourorg001
#
# 5. Uncomment the backend block above and update the storage_account_name
#
# 6. Initialize backend (migrate existing state):
#    terraform init -migrate-state
#
# 7. Verify state is in Azure Storage:
#    az storage blob list \
#      --container-name tfstate \
#      --account-name sttfstateyourorg001 \
#      --auth-mode login

# Alternative: Use environment variables for backend configuration
# This keeps sensitive values out of version control
# 
# Create a file: backend-config.tfvars (add to .gitignore)
# storage_account_name = "sttfstateyourorg001"
# container_name       = "tfstate"
# key                  = "bing-custom-search/terraform.tfstate"
# resource_group_name  = "rg-terraform-state"
#
# Then initialize with:
# terraform init -backend-config=backend-config.tfvars

# Security Best Practices:
# - Enable soft delete on storage account
# - Enable versioning for blob containers
# - Use Azure AD authentication (use_azuread_auth = true)
# - Enable storage account firewall rules to limit access
# - Use private endpoints for storage account
# - Enable Azure Defender for Storage
# - Regularly backup the state file
# - Use separate storage accounts per environment (dev/staging/prod)
