# Project Summary: Grounding with Bing Custom Search + Terraform + Azure Foundry

## 📋 Overview

This project provides a complete Terraform infrastructure-as-code solution for deploying and configuring **Grounding with Bing Custom Search** resources for use with **Azure AI Foundry** agents.

## 📁 Project Structure

```
TF-BingSearchGrounding/
├── providers.tf              # Terraform provider configuration (Azure, Random)
├── variables.tf              # Input variables with defaults and validation
├── main.tf                   # Main resource definitions (RG, Bing Search)
├── outputs.tf                # Output values (IDs, endpoints, keys)
├── README.md                 # Comprehensive documentation
├── QUICKSTART.md             # 5-minute deployment guide
├── terraform.tfvars.example  # Example variable values
├── .gitignore               # Git ignore patterns for Terraform
└── examples/                 # Usage examples
    ├── README.md
    └── agent_with_bing_search.py  # Python integration example
```

## ✅ What Was Created

### 1. **Terraform Configuration Files**

- **providers.tf**: Configures Azure Resource Manager (azurerm ~>4.0) and Random providers
- **variables.tf**: Defines customizable inputs for resource names, location, domains, tags
- **main.tf**: Creates:
  - Azure Resource Group
  - Microsoft.Bing resource provider registration
  - Bing Custom Search (Cognitive Services) resource
  - Configuration instructions output
- **outputs.tf**: Exposes resource details, endpoints, and access keys

### 2. **Documentation**

- **README.md**: Full documentation with:
  - Prerequisites and compliance warnings
  - Step-by-step deployment guide
  - Post-deployment configuration instructions
  - Azure Foundry integration steps
  - Security best practices
  - Troubleshooting guide
  
- **QUICKSTART.md**: Rapid deployment guide (5 minutes)

- **terraform.tfvars.example**: Template for customization

### 3. **Code Examples**

- **Python example**: Shows how to use the deployed resource with Azure AI Foundry SDK
  - Agent creation with Bing grounding
  - Running queries with web search
  - Retrieving citations and sources

## 🚀 Key Features

### Terraform Best Practices Followed

✅ **Latest Provider Versions**: Uses azurerm ~>4.0 (latest stable)  
✅ **Resource Provider Registration**: Automatically registers Microsoft.Bing  
✅ **Input Validation**: SKU validation for correct tier  
✅ **Random Suffixes**: Ensures unique resource names  
✅ **Sensitive Outputs**: Keys marked as sensitive  
✅ **Tags Support**: Comprehensive tagging for resource management  
✅ **Formatted Code**: Follows HashiCorp style guide  

### Azure Best Practices

✅ **Security**: Managed identities supported, keys stored securely  
✅ **Resource Organization**: Logical resource grouping  
✅ **Compliance Awareness**: Clear warnings about data boundaries  
✅ **Cost Management**: Tags for cost tracking  
✅ **Documentation**: Comprehensive guides and examples  

## 🎯 Usage Scenarios

### 1. **Development/Testing**
```powershell
terraform apply -auto-approve
# Configure in portal
# Test with Azure AI Foundry
```

### 2. **Production Deployment**
```powershell
# Create custom tfvars
cp terraform.tfvars.example terraform.tfvars
# Edit tfvars with production values
terraform apply
```

### 3. **CI/CD Integration**
```yaml
# Azure DevOps / GitHub Actions
- terraform init
- terraform validate
- terraform plan
- terraform apply -auto-approve
```

## 📊 Resources Created

| Resource Type | Azure Resource | Purpose |
|---------------|----------------|---------|
| Resource Group | `azurerm_resource_group` | Container for resources |
| Provider Registration | `azurerm_resource_provider_registration` | Enables Microsoft.Bing |
| Cognitive Account | `azurerm_cognitive_account` | Bing Custom Search (kind: Bing.CustomSearch.v7) |

## 🔐 Security Considerations

- Access keys are output as sensitive values
- Resource keys should be stored in Azure Key Vault for production
- RBAC roles required: Contributor or Owner
- Data flows outside Azure compliance boundary (documented)
- Compliance warnings provided in README

## 💰 Cost Implications

- **SKU S1**: Pay-per-transaction model
- Costs incurred per Bing search query
- See: https://www.microsoft.com/en-us/bing/apis/grounding-pricing
- Tags enable cost tracking and allocation

## 🔄 Deployment Workflow

1. **Initialize**: `terraform init -upgrade`
2. **Validate**: `terraform validate`
3. **Plan**: `terraform plan -out main.tfplan`
4. **Apply**: `terraform apply -auto-approve`
5. **Configure**: Use Azure Portal to create configuration instance
6. **Connect**: Link to Azure AI Foundry agent
7. **Test**: Run queries with web grounding

## 🧪 Testing the Deployment

After deployment, verify:

```powershell
# Check resource exists
az resource show --ids $(terraform output -raw bing_custom_search_id)

# List configurations (after portal setup)
# Navigate to portal and verify configuration instance

# Test with Python example
cd examples
python agent_with_bing_search.py
```

## 📚 Integration with Azure AI Foundry

Post-deployment steps:

1. **Portal Configuration**:
   - Create configuration instance
   - Add allowed/blocked domains
   - Configure ranking and subpages

2. **Foundry Connection**:
   - Navigate to AI Foundry portal
   - Create connection to Bing resource
   - Attach to agent as knowledge tool

3. **Agent Usage**:
   - Agent automatically uses Bing for grounding
   - Citations provided in responses
   - Search queries visible in run steps

## 🛠️ Customization Options

### Variables to Customize

- **resource_group_name**: Your RG name
- **location**: Azure region (eastus, westus2, etc.)
- **bing_custom_search_name**: Resource name
- **allowed_domains**: List of domains to search
- **blocked_domains**: Domains to exclude
- **include_subpages**: Boolean for subpage inclusion
- **tags**: Custom tags for organization

### Configuration Instances

You can create multiple configuration instances for:
- Different domain sets
- Different use cases
- Different ranking strategies
- Different agents

## 📝 Next Steps

1. **Deploy the infrastructure**:
   ```powershell
   terraform apply -auto-approve
   ```

2. **Configure in Azure Portal**:
   - Follow README.md instructions
   - Create configuration instance
   - Add your domains

3. **Create AI Foundry connection**:
   - Link resource to agent
   - Test with sample queries

4. **Integrate into application**:
   - Use Python example as template
   - Build your AI agent workflow
   - Implement proper error handling

5. **Monitor and optimize**:
   - Track costs with tags
   - Monitor search queries
   - Refine domain configurations

## 📞 Support Resources

- **Terraform Issues**: Check providers.tf for version compatibility
- **Azure Issues**: Use Azure Portal → Support
- **Documentation**: See README.md for comprehensive guides
- **Examples**: Check examples/ directory for code samples

## ✨ Highlights

✅ **Production-Ready**: Follows Terraform and Azure best practices  
✅ **Well-Documented**: Comprehensive README and quick start guide  
✅ **Secure**: Sensitive values protected, RBAC considerations  
✅ **Flexible**: Highly customizable via variables  
✅ **Complete**: Includes examples and integration guides  
✅ **Compliant**: Clear compliance and data boundary warnings  

---

**Ready to deploy?** See [QUICKSTART.md](QUICKSTART.md) for 5-minute deployment!

**Need details?** See [README.md](README.md) for comprehensive documentation!

**Want to integrate?** See [examples/](examples/) for code samples!
