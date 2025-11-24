# Deployment Notes - Grounding with Bing Search for Azure AI Foundry

## Deployment Status: ✅ SUCCESS

Successfully deployed **Grounding with Bing Custom Search** resource for Azure AI Foundry.

## Key Findings

### Working Configuration
- **Resource Type**: `Microsoft.Bing/accounts@2025-05-01-preview`
- **Kind**: `Bing.GroundingCustomSearch`
- **SKU**: `G2` (Required - S1 does not work)
- **Location**: `global` (Required for all Bing resources)
- **Schema Validation**: Must be disabled (`schema_validation_enabled = false`)

### Standard Grounding Search Status
The `Bing.GroundingSearch` kind value **is not currently supported** in the API version `2025-05-01-preview`.
- Tested kind values: `Bing.GroundingSearch`, `GroundingSearch`, `BingGrounding`, `Bing` - all failed
- Error: `InvalidApiSetId: Invalid kind`
- This appears to be a limitation or undocumented feature of the current API version

## Deployed Resources

### Resource Details
```
Name: bing-grounding-custom-pm7aq1
Kind: Bing.GroundingCustomSearch
SKU: G2
Location: global
Status: Succeeded
```

### Resource ID
```
/subscriptions/82292e9d-a706-480d-9341-63e0bd5489a9/resourceGroups/rg-bing-custom-search/providers/Microsoft.Bing/accounts/bing-grounding-custom-pm7aq1
```

### Azure Portal URL
```
https://portal.azure.com/#@/resource/subscriptions/82292e9d-a706-480d-9341-63e0bd5489a9/resourceGroups/rg-bing-custom-search/providers/Microsoft.Bing/accounts/bing-grounding-custom-pm7aq1
```

## Next Steps

### 1. Configure Custom Search Instance
After deployment, you need to create a configuration instance in the Azure Portal:

1. Navigate to the resource in Azure Portal (use URL above)
2. Go to **Resource Management** > **Configurations**
3. Click **Create a new configuration**
4. Configure:
   - **Name**: Give your configuration a name (e.g., "default-config")
   - **Allowed Domains**: Add domains to search (e.g., `https://microsoft.com`)
   - **Blocked Domains**: Add domains to exclude (optional)
   - **Include Subpages**: Enable/disable subpage searching
5. Save the configuration

### 2. Connect to Azure AI Foundry Agent
Once configured, you can use this resource in Azure AI Foundry:

```python
# Example: Connecting Grounding with Bing Custom Search to an AI Agent
from azure.ai.foundry import AgentsClient

agents_client = AgentsClient(...)

agent = agents_client.create_agent(
    model="gpt-4",
    tools=[
        {
            "type": "bing_grounding",
            "bing_grounding": {
                "search_configurations": [
                    {
                        "connection_id": "/subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.CognitiveServices/accounts/<foundry>/projects/<project>/connections/<connection-name>",
                        "count": 7,
                        "market": "en-US",
                        "set_lang": "en"
                    }
                ]
            }
        }
    ]
)
```

### 3. Testing
Create a thread and test the grounding capability:
- Ask questions that require web search
- Verify citations are included in responses
- Check that search is limited to your configured domains

## Important Notes

### Pricing
- Grounding with Bing Custom Search incurs costs per transaction
- See pricing: https://www.microsoft.com/bing/apis/grounding-pricing

### Data Processing
- Data is transferred outside Azure compliance boundary to Bing services
- Subject to Bing's terms of use: https://www.microsoft.com/bing/apis/grounding-legal
- Review compliance requirements before production use

### Limitations
- Only searches public domains indexed by Bing
- Cannot search private or non-indexed content
- Results depend on Bing's web index freshness
- Network access required (no VPN/Private Endpoints)

## Troubleshooting

### Common Issues

**Issue**: "Invalid kind" error
- **Solution**: Ensure kind is exactly `Bing.GroundingCustomSearch` (case-sensitive)
- **Solution**: Verify SKU is `G2` (not S1 or S0)

**Issue**: Schema validation errors
- **Solution**: Set `schema_validation_enabled = false` in azapi_resource

**Issue**: Cannot create standard Grounding Search
- **Status**: This kind is not currently available in API 2025-05-01-preview
- **Workaround**: Use Custom Search and configure broadly

## Migration from Classic Bing Custom Search

If migrating from the retired Bing Custom Search API (kind: `Bing.CustomSearch`):

### Key Differences
| Aspect | Classic (Retired) | Grounding (Active) |
|--------|------------------|-------------------|
| Kind | `Bing.CustomSearch` | `Bing.GroundingCustomSearch` |
| API Version | `2020-06-10` | `2025-05-01-preview` |
| SKU | S1 | G2 |
| Purpose | Direct API calls | AI Foundry Agent integration |

### Migration Steps
1. Create new Grounding resource (already done via this Terraform)
2. Recreate configurations in new resource
3. Update AI Foundry connections to point to new resource
4. Test thoroughly before retiring old resource
5. Delete classic resource after migration complete

## References

- [Grounding with Bing Custom Search Documentation](https://learn.microsoft.com/en-us/azure/ai-foundry/agents/how-to/tools/bing-custom-search)
- [Azure AI Foundry Agents](https://learn.microsoft.com/en-us/azure/ai-foundry/agents/)
- [Bing Grounding Terms of Use](https://www.microsoft.com/bing/apis/grounding-legal)
- [Terraform AzAPI Provider](https://registry.terraform.io/providers/Azure/azapi/latest)
