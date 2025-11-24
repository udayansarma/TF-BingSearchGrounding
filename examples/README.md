# Azure AI Foundry - Bing Custom Search Integration Example

This directory contains example code for using the deployed Bing Custom Search resource with Azure AI Foundry agents.

## Prerequisites

```bash
pip install azure-ai-projects azure-identity python-dotenv
```

## Environment Variables

Create a `.env` file:

```env
AZURE_AI_PROJECT_ENDPOINT=https://<your-resource>.services.ai.azure.com/api/projects/<project-name>
BING_CONNECTION_NAME=<your-bing-connection-name>
AGENT_MODEL=gpt-4o
```

## Example Usage

See `agent_with_bing_search.py` for a complete example of:
- Creating an Azure AI Agent
- Connecting Grounding with Bing Custom Search
- Running queries with web grounding
- Retrieving citations and sources

## Running the Example

```bash
python agent_with_bing_search.py
```

The agent will:
1. Create a thread
2. Process your query using Bing Custom Search for grounding
3. Return a response with web citations
4. Display the sources used

## Configuration Options

You can customize the Bing search parameters:

- `count`: Number of search results (default: 5, max: 50)
- `freshness`: Filter by time (Day, Week, Month, or date range)
- `market`: Market for results (e.g., "en-US")

See the code example for implementation details.
