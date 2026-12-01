import { CopilotKitProvider } from "@copilotkit/react-native/headless";
import { MeetingChat } from "./src/MeetingChat";

const runtimeUrl = "http://10.0.2.2:8322/use-interrupt/api/copilotkit"; // CHANGED: emulator host 10.0.2.2 and harness port (doc: localhost:8200; the quickstart gives 10.0.2.2 for Android emulators)

export default function App() {
  return (
    <CopilotKitProvider runtimeUrl={runtimeUrl}>
      <MeetingChat />
    </CopilotKitProvider>
  );
}
