// ADDED: Copilot Runtime for the guide pages that show a Deep Agent (port 8322). No React Native page
// shows how to serve a Deep Agent or wire it into the runtime (FINDINGS.md #1). The agents run on the
// LangGraph dev server (backend/langgraph.json, `langgraph dev`, 8323): the Copilot Runtime page says
// LangGraph agents are bound by `graphId` to a key in the deployment's langgraph.json, and that
// `agents` takes the `@ag-ui/<framework>` wrapper (here `LangGraphAgent` from @ag-ui/langgraph).
// One runtime per page, mounted at /<page-id>/api/copilotkit, with the agent ids that page's
// frontend asks for. Built like the quickstart's server.ts (createCopilotNodeListener, cors: true).
import { createServer, type IncomingMessage, type ServerResponse } from "node:http";
import { LangGraphAgent } from "@ag-ui/langgraph";
import { CopilotRuntime } from "@copilotkit/runtime/v2";
import { createCopilotNodeListener } from "@copilotkit/runtime/v2/node";

const DEPLOYMENT_URL = process.env.LANGGRAPH_URL ?? "http://localhost:8323";

// page id -> { agent id the page's frontend uses: graph id in backend/langgraph.json }
const PAGES: Record<string, Record<string, string>> = {
  "frontend-tools": { default: "frontend_tools" },
  "tool-based": { default: "frontend_tools" },
  "tool-rendering": { default: "tool_rendering" },
  // CHANGED: the page's chat uses agentName="researcher"; the page's only agent is the language one.
  "state-rendering": { default: "shared_state", researcher: "shared_state" },
  "shared-state": { default: "shared_state" },
  "state-streaming": { default: "state_streaming" },
  // CHANGED: no agent on the page; the CopilotKit-middleware agent from Frontend Tools.
  "agent-readonly": { default: "frontend_tools" },
  // CHANGED: useHumanInTheLoop needs only the middleware ("forwards a useHumanInTheLoop tool to the
  // model, the same way it forwards any frontend tool"); the page's agent.py is for useInterrupt.
  "human-in-the-loop": { default: "frontend_tools" },
  // CHANGED: the frontends ask for "gen-ui-interrupt" / "interrupt-headless"; the agent is the
  // useInterrupt page's AgentNameMiddleware agent (the only interrupt agent the pages give).
  "use-interrupt": { "gen-ui-interrupt": "interrupt", default: "interrupt" },
  "headless-interrupts": { "interrupt-headless": "interrupt", default: "interrupt" },
};

type Listener = (req: IncomingMessage, res: ServerResponse) => unknown;
const listeners: [string, Listener][] = Object.entries(PAGES).map(([page, ids]) => {
  const agents = Object.fromEntries(
    Object.entries(ids).map(([id, graphId]) => [id, new LangGraphAgent({ deploymentUrl: DEPLOYMENT_URL, graphId })]),
  );
  const runtime = new CopilotRuntime({ agents });
  return [`/${page}/`, createCopilotNodeListener({ runtime, basePath: `/${page}/api/copilotkit`, cors: true }) as Listener];
});

const port = Number(process.env.PORT ?? 8322);
createServer((req, res) => {
  const hit = listeners.find(([prefix]) => (req.url ?? "").startsWith(prefix));
  if (hit) return hit[1](req, res);
  res.writeHead(req.url === "/" ? 200 : 404, { "content-type": "text/plain" });
  res.end(req.url === "/" ? "page runtimes: " + Object.keys(PAGES).join(", ") : "not found");
}).listen(port, () => console.log(`page runtimes listening at http://localhost:${port}/<page>/api/copilotkit`));
