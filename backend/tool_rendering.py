# Tool Call Rendering, "The backend tool definition" > "Give your Deep Agent a tool to call", Python tab (agent.py).
from deepagents import create_deep_agent
from langchain_openai import ChatOpenAI
from langchain.tools import tool

@tool
def get_weather(location: str):
    """
    Get the weather for a given location.
    """
    return f"The weather for {location} is 70 degrees."

agent = create_deep_agent(
    model=ChatOpenAI(model="gpt-6-luna", reasoning_effort="none"),
    tools=[get_weather],
    system_prompt="You are a helpful assistant.",
)
