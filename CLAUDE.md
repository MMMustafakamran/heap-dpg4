# heap-dpg4: Deep Agents (Python) + react-native

<!-- GENERATED from registry.json by 2-shared/qa-kit/registry.py. Do not edit: change the registry entry. -->

Docs QA harness for CopilotKit + Deep Agents (Python) (react-native): https://docs.copilotkit.ai/react-native/deepagents. One route per doc page, doc code verbatim, one clip per page. The goal is to show doc defects; fixes that hide one are banned. Overview: [README.md](README.md).

## Rules

`.qa/` is the vendored copy of the shared tooling and rules (written by the sync script; never edit it here). Only the core is always loaded; open the pack for the job at hand.

@.qa/rules/CORE.md

- Building or changing a page, probing, findings: [.qa/rules/packs/build.md](.qa/rules/packs/build.md)
- Recorder actions, evidence, Notepad note: [.qa/rules/packs/clip.md](.qa/rules/packs/clip.md)
- Narration: [.qa/rules/packs/voice.md](.qa/rules/packs/voice.md)
- Doc drift and versions: [.qa/rules/packs/drift.md](.qa/rules/packs/drift.md)
- Report rows: [.qa/rules/packs/report.md](.qa/rules/packs/report.md)
- Reviewing clips: [.qa/rules/packs/review.md](.qa/rules/packs/review.md)

## This repo

- GitHub: `MMMustafakamran/heap-dpg4` (branch `main`), peer `none yet`.
- Ports (never 3000 / 8000):
  - **8320**: Metro (React Native dev server); the debug app reaches it at 10.0.2.2:8320
  - **8321**: quickstart Copilot Runtime (MyCopilotApp/server.ts)
  - **8322**: page runtimes (MyCopilotApp/runtime/pages-server.ts), one per guide page with an agent
  - **8323**: Deep Agents server (langgraph dev, backend/langgraph.json)
  - **8329**: emulator screen mirror (recorder frontendUrl)
- Keys: `OPENAI_API_KEY`. Names in `.env.example`; values in gitignored env files locally and GitHub secrets in CI. Never print or commit them.
- Built in fast mode (2026-12-01): no local probe yet; statuses anchored on the team doc, every page `probed: false` until the first CI run.
- Start everything: `bash start-all.sh`. Recorder: `autorecorder/` (`npm run record -- --pages=<id>`, `doctor`); `autorecorder/core/` is generated, never edited here.
- `assignment.json` is the single record per page: status, findings, clip and Loom link, and for a finding clip its doc evidence, Notepad note and level (`finding`).
