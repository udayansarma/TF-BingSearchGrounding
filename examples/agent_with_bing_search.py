"""
Azure AI Foundry Agent with Grounding with Bing Custom Search

This example demonstrates how to create and use an AI agent with 
Grounding with Bing Custom Search for web-grounded responses.

Prerequisites:
    pip install azure-ai-projects azure-identity python-dotenv

Environment Variables:
    AZURE_AI_PROJECT_ENDPOINT: Your AI Foundry project endpoint
    BING_CONNECTION_NAME: Name of your Bing connection
    AGENT_MODEL: Model deployment name (e.g., gpt-4o)
"""

import os
from azure.ai.projects import AIProjectClient
from azure.identity import DefaultAzureCredential
from azure.ai.projects.models import (
    BingGroundingConnection,
    BingCustomSearchConfiguration,
)
from dotenv import load_dotenv

# Load environment variables
load_dotenv()


def create_agent_with_bing_search():
    """Create an AI agent with Bing Custom Search grounding."""
    
    # Initialize project client
    project_endpoint = os.getenv("AZURE_AI_PROJECT_ENDPOINT")
    credential = DefaultAzureCredential()
    
    project_client = AIProjectClient.from_connection_string(
        credential=credential,
        conn_str=project_endpoint,
    )
    
    # Configure Bing Custom Search connection
    bing_connection = BingGroundingConnection(
        connection_id=os.getenv("BING_CONNECTION_NAME")
    )
    
    # Optional: Configure search parameters
    bing_config = BingCustomSearchConfiguration(
        instance_name="your-config-name",  # From Azure Portal configuration
        count=10,  # Number of search results
        freshness="Week",  # Time filter: Day, Week, Month
    )
    
    # Create agent with Bing Custom Search tool
    agent = project_client.agents.create_agent(
        model=os.getenv("AGENT_MODEL", "gpt-4o"),
        name="Web Grounded Assistant",
        instructions="""You are a helpful assistant that provides accurate, 
        up-to-date information by searching the web when needed. Always cite 
        your sources and provide URLs for reference.""",
        tools=[
            {
                "type": "bing_grounding",
                "bing_grounding": {
                    "connection": bing_connection,
                    "configuration": bing_config,
                }
            }
        ],
    )
    
    print(f"✅ Created agent: {agent.id}")
    return project_client, agent


def run_query(project_client, agent, query: str):
    """Run a query with the agent and display results."""
    
    print(f"\n🔍 Query: {query}")
    
    # Create a thread for conversation
    thread = project_client.agents.threads.create()
    print(f"📝 Created thread: {thread.id}")
    
    # Create a message in the thread
    message = project_client.agents.messages.create(
        thread_id=thread.id,
        role="user",
        content=query,
    )
    
    # Run the agent
    run = project_client.agents.runs.create_and_process(
        thread_id=thread.id,
        assistant_id=agent.id,
    )
    
    print(f"⚙️  Run status: {run.status}")
    
    # Get messages from the thread
    messages = project_client.agents.messages.list(thread_id=thread.id)
    
    # Display assistant's response
    for msg in messages:
        if msg.role == "assistant":
            print(f"\n💬 Assistant Response:")
            for content in msg.content:
                if hasattr(content, "text"):
                    print(content.text.value)
                    
                    # Display citations if available
                    if hasattr(content.text, "annotations"):
                        print("\n📚 Sources:")
                        for annotation in content.text.annotations:
                            if hasattr(annotation, "url"):
                                print(f"  - {annotation.url}")
    
    # Display run steps (to see Bing search queries)
    run_steps = project_client.agents.runs_steps.list(
        run_id=run.id, 
        thread_id=thread.id
    )
    
    print("\n🔎 Search Queries Made:")
    for step in run_steps.get("data", []):
        if step.get("type") == "tool_calls":
            for tool_call in step.get("step_details", {}).get("tool_calls", []):
                if tool_call.get("type") == "bing_grounding":
                    search_query = tool_call.get("bing_grounding", {}).get("query")
                    if search_query:
                        print(f"  - {search_query}")
    
    return thread.id, run.id


def main():
    """Main execution function."""
    
    print("🚀 Starting Azure AI Foundry Agent with Bing Custom Search")
    print("=" * 70)
    
    # Create agent
    project_client, agent = create_agent_with_bing_search()
    
    # Example queries
    queries = [
        "What are the latest features in Azure AI Foundry?",
        "How do I deploy a model to Azure AI?",
        "What is Grounding with Bing Custom Search?",
    ]
    
    try:
        for query in queries:
            thread_id, run_id = run_query(project_client, agent, query)
            print("\n" + "-" * 70)
    
    finally:
        # Cleanup: Delete agent
        project_client.agents.delete_agent(agent.id)
        print(f"\n🧹 Cleaned up agent: {agent.id}")


if __name__ == "__main__":
    main()
