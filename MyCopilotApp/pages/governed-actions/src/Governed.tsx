// ADDED: registers the page's tool-call approval under the provider.
import { useGovernedActionTool } from "./GovernedActionTool";

export function Governed() {
  useGovernedActionTool();
  return null;
}
