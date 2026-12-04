# Findings: CopilotKit docs, Deep Agents (Python) + React Native

Open doc defects for https://docs.copilotkit.ai/react-native/deepagents, found by following each page verbatim in this harness and run on an Android emulator (API 36); statuses not yet re-probed in this repo.

Stack: `@copilotkit/react-native` 1.90.2, `@copilotkit/runtime` 1.90.2, `@ag-ui/client` 1.0.5, `@ag-ui/langgraph` 0.0.46, React Native 0.88.1 (React Native CLI), React 19.3.0, Expo 58.0.26 (Expo modules), `react-native-streamdown` 0.3.0, `react-native-worklets` 0.14.0, `@babel/core` / `@babel/traverse` pinned 7.29.13 / 7.29.14 · `deepagents` 0.7.43, `copilotkit` 0.1.97, `langchain` 1.5.2, `langchain-openai` 1.8.5, `langgraph` 1.2.24, `langgraph-cli` 0.4.44 (`langgraph dev`) · Node 26.7.0, npm 12, Python 3.13 · Android emulator API 36 (x86_64) · Microsoft Windows 11 Pro · docs snapshot 2026-11-30.

### [Quickstart](https://docs.copilotkit.ai/react-native/deepagents)

**Dev blockers**

**#1** Already reported (quickstart works on the built-in agent, Deep Agents setup missing). The quickstart never connects a Deep Agent: `server.ts` registers CopilotKit's built-in agent (`BuiltInAgent`, `openai:gpt-6-luna`), and no React Native Deep Agents page shows how to serve a Deep Agent (a LangGraph deployment / `langgraph.json`, or an AG-UI endpoint) or register it in the runtime.
- **Result:** following the page gives a chat that talks to the built-in agent, never to a Deep Agent; every guide page's `create_deep_agent(...)` needs that wiring, which the reader has to work out alone.
- **Confirmed by harness:** `backend/langgraph.json` + `langgraph dev` (`ADDED:`) and `MyCopilotApp/runtime/pages-server.ts` (`ADDED:`, `LangGraphAgent` from `@ag-ui/langgraph`) serve the guide pages' agents.

**Minor notes**
- # Guide pages set `runtimeUrl = "http://localhost:8200/api/copilotkit"`; on the Android emulator `localhost` is the device (the comment points to the quickstart's `10.0.2.2`).
- # No React Native Deep Agents page gives a Python install step (`deepagents`, `copilotkit`, `langchain-openai`).

### [Prebuilt Components](https://docs.copilotkit.ai/react-native/deepagents/prebuilt-components)

**Minor notes**
- # A fresh install today resolves `@babel/core` / `@babel/traverse` 7.29.16, which makes every reply rendered with `@copilotkit/react-native/components` crash (`[Worklets] Tried to synchronously call a Remote Function`, from `remend`). Pinned in the harness to 7.29.13 / 7.29.14.
- # Prebuilt Components / Markdown: `react-native-streamdown` needs `react-native-worklets` Bundle Mode (Babel plugin, Metro config, a Metro patch), only described in that library's own guide.

### [Markdown Rendering](https://docs.copilotkit.ai/react-native/deepagents/custom-look-and-feel/markdown)

**Minor notes**
- # Markdown Rendering and Multimodal Attachments: the message list the snippets plug into is left to the reader (harness list added).

### [Frontend Tools](https://docs.copilotkit.ai/react-native/deepagents/frontend-tools)

**Minor notes**
- # Frontend Tools / Components as Tools: step 1's `agent.py` uses `SYSTEM_PROMPT`, defined only in step 2 (NameError in the doc's order); step 3 "Register a tool in the browser" is web code (`@copilotkit/react-core/v2`, `alert`). On Frontend Tools the prompt names `render_bar_chart`, not `filter_tasks`.

### [Tool Call Rendering](https://docs.copilotkit.ai/react-native/deepagents/generative-ui/tool-rendering)

**Minor notes**
- # Tool Call Rendering: `WeatherCard` parses a JSON `temperature` from `result`, but the page's `get_weather` returns a plain string (the page says so), so the card shows the string.

### [State Rendering](https://docs.copilotkit.ai/react-native/deepagents/generative-ui/state-rendering)

**Dev blockers**

**#2** The frontend renders a `researcher` agent's `status`, `draft`, `completed` and `total`, but the page never gives that agent: its only Deep Agent is the Shared State `language` agent (`LanguageStateMiddleware`, `expose_state=["language"]`), which writes none of those keys.
- **Doc:** "To check it, ask the researcher agent to write a report. The status line and the counter change while the agent runs, and the draft grows as the agent updates `draft` in its state."
- **Result:** the agent writes the report in the chat, `ResearchProgress` stays at "Idle" / "0 of ? complete". The harness registers the page's agent as `researcher` (`CHANGED:` wiring in `MyCopilotApp/runtime/pages-server.ts`).

### [Shared State](https://docs.copilotkit.ai/react-native/deepagents/shared-state)

**Dev blockers**

**#3** The React Native `NotesCard` renders `state.notes`, but the page's Deep Agent only declares and exposes `language` and has no tool or step that writes `notes`; the code that reads and writes `language` is web code (`ui/app/page.tsx`, `@copilotkit/react-core/v2`, `<div>` / `<button>`), introduced with "Deep Agents has no live demo on this page yet".
- **Result:** asked to remember something, the agent answers in the chat and `NotesCard` stays empty.

### [Render agent state in your app](https://docs.copilotkit.ai/react-native/deepagents/shared-state/rendering-in-app)

**Dev blockers**

**#17** Already reported: the board state renders on screen, but the agent does not answer according to the state's attributes. The page gives no Deep Agents state setup; it only says "If the backend owns the initial state, define it in the shared-state setup for your framework."
- **Result (previous run):** board renders and the agent replies; to re-check in this repo's first probe.

### [State Streaming](https://docs.copilotkit.ai/react-native/deepagents/shared-state/streaming)

**Dev blockers**

**#4** The page's Deep Agent streams `report_research_progress.searches` into the `searches` key, but the React Native `DocumentView` reads `agent.state.document`; the `document` / `write_document` sample the frontend matches is marked "Not available for Langchain DeepAgents yet".
- **Doc:** "Ask the agent to write a short poem. The `document` text grows on your screen while the agent writes."
- **Result:** nothing streams into `DocumentView`; the poem only appears as a chat reply.

### [Agent Read-Only Context](https://docs.copilotkit.ai/react-native/deepagents/shared-state/agent-readonly)

**Minor notes**
- # Agent Read-Only Context: "The setup above shows the code for your framework", but the page has no Deep Agents setup (the harness uses the Frontend Tools middleware agent).

### [HITL Overview](https://docs.copilotkit.ai/react-native/deepagents/human-in-the-loop)

**Dev blockers**

**#12** Already reported. HITL Overview: the `useInterrupt` steps' frontend is web code (`app/page.tsx`, `<form>`); `useHumanInTheLoop` needs only an agent with `CopilotKitMiddleware`, which the page describes but whose `agent.py` is the interrupt agent (the harness uses the Frontend Tools agent).

### [Pausing the Agent for Input](https://docs.copilotkit.ai/react-native/deepagents/human-in-the-loop/useInterrupt)

**Dev blockers**

**#5** The React Native `MeetingChat` answers a `schedule_meeting` interrupt (topic, time slot), but that backend is marked "Not available for Langchain DeepAgents yet"; the page's only Deep Agent interrupts to ask for the agent's own name (`AgentNameMiddleware`).
- **Doc:** "Ask the agent to book a call. The picker appears in the chat. Tap **Tomorrow at 09:00**, and the agent confirms the time."
- **Result:** the picker ("Pick a time for a call") answers the name question; the chosen slot is stored as the agent's name and the agent never confirms a meeting time. The harness registers the page's agent as `gen-ui-interrupt` (`CHANGED:` wiring).

### [Headless Interrupts](https://docs.copilotkit.ai/react-native/deepagents/human-in-the-loop/headless)

**Dev blockers**

**#16** Already reported (no backend code). The page gives no agent (`interrupt-headless`); the harness uses the Pausing the Agent for Input agent, whose question is the agent's name, not a call slot.

### [Governed Action Approval UI](https://docs.copilotkit.ai/react-native/deepagents/human-in-the-loop/governed-actions)

**Dev blockers**

**#14** Already reported. The interrupt path's only agent is LangChain Python ("In a LangChain Python agent"; said "LangGraph" until the 2026-12-04 doc rename); the page is run with its `useHumanInTheLoop` path on the quickstart agent. The server example is LangChain Python (`from langchain_core.tools import tool`), not Deep Agents.

### [Sub-agents](https://docs.copilotkit.ai/react-native/deepagents/multi-agent/subagents)

**#18** N/A: the page says "Not available for Langchain DeepAgents yet." and gives no Deep Agents code. Not tested, no clip.
