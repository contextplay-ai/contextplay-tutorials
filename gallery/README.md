<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Example gallery

Find the column that looks like your app and the row with your framework. Each page builds one file step by step, calls a real model, changes one instruction and compares the two answers.

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

| Framework | 1. One prompt | 2. Your documents | 3. One tool | 4. Several tools | 5. A team |
| --- | --- | --- | --- | --- | --- |
| [LangGraph](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph-multi-agent.html) |
| [LangChain](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langchain-multi-agent.html) |
| [Deep Agents](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-deepagents-multi-agent.html) |
| [Google ADK](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk-multi-agent.html) |
| [CrewAI](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai-multi-agent.html) |
| [Plain Python](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-python-multi-agent.html) |
| [Node.js](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node.html) | [Level 1](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node-simple-prompt.html) | [Level 2](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node-rag.html) | [Level 3](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node-one-tool.html) | [Level 4](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node-many-tools.html) | [Level 5](https://contextplay-ai.github.io/contextplay/docs/handbook/example-node-multi-agent.html) |

You need your own Anthropic or OpenAI key, and Python 3.11 or later (up to 3.13 for CrewAI) or Node.js 20 or later. The Plain Python and Node.js pages use Claude. Plan 10 to 20 minutes for a page. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers what a run costs: 3 to 16 model calls with our scripted test model, and more or fewer with a live one.

## The five apps

| Level | You build | You learn to |
| --- | --- | --- |
| 1. One prompt | A help desk that answers one question | Compare an old and a new instruction |
| 2. Your documents | A search over a small museum guide | Change the instruction and keep the pages it found |
| 3. One tool | An agent that looks up a time | Replay the last call without running the tool again |
| 4. Several tools | An agent that plans a visit | See whether an edit changes the tools the agent picks |
| 5. A team | A scout, a cashier and a host | Edit one agent and follow the effect to the last one |

Start with level 1 if ContextPlay is new to you.

## More examples

- [Open the museum workflows in Studio](https://contextplay-ai.github.io/contextplay/docs/handbook/studio-museum.html) runs copies of these five apps on a web page on your machine, with a scripted model and no key. You need Rust 1.89 or later, Python 3.11 or later and 15 minutes.
- [Offline example files](offline-files.md) lists 63 small files that run without a key.

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
