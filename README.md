# agy-configs

Personal Antigravity customizations: workspace rules, a Helium routine worker subagent, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── .agents/
│   └── environment.json           # Auto-runs scripts/install-remote.sh on Remote Agents boot
├── agents/                        # Worker subagent (.md)
│   └── helium-worker.md           # Fast routine worker for code, research, emails, and Workspace reads/writes (model: flash)
├── rules/
│   └── AGENTS.md                  # Always-on workspace, PR workflow, and delegation rules
├── scripts/
│   └── install-remote.sh          # Idempotent Remote Agents installer (~/.gemini & ~/.agents)
└── skills/
    └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
```

## Workflow & Setup

### 1. Main Conversation Model (Planning, Verification & Complex Work)
Select a frontier primary model in the main conversation such as standalone **`Gemini Neon (High)`**:
- Owns **all planning**, architectural/design decisions, and **final verification** (reviewing worker summaries/outputs and integrated code diffs against requirements; spot-reading live Docs/Sheets directly only when high-stakes or ambiguous).
- Handles **all complex/hard coding, debugging, and high-stakes authoring** directly (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic, ambiguous design/strategy specs)—offloading only routine sub-tasks (reading/summarizing code, docs, emails, logs, research, or applying already-planned formatting/table updates to Docs/Sheets/Slides) to `helium-worker`.
- Keeps conversational replies, quick 1–2 step trivial lookups/edits, and all git/PR operations directly in the main conversation.

*(If you instead select Antigravity's built-in **Orchestrator** with `Neon High` + `Helium High`, note that Orchestrator already executes single-track routine steps on Helium in-chat; `helium-worker` then adds value mainly for parallel tracks and offloading bulky email/doc/research context.)*

### 2. Routine Worker (`helium-worker`, `model: flash`)
- Handles **multi-step, bulky/noisy, or parallelizable routine work** delegated by the main conversation—reading/summarizing emails (and saving drafts), reading or writing/updating/formatting Google Docs, Sheets, Slides, Drive files, and Calendar events, web/codebase research, routine coding, tests, and running verification commands.
- Invoked with explicit `Model: "flash"` and a self-contained brief, singly for a routine task or concurrently in a single `invoke_subagent` call when 2+ independent tracks can run in parallel (using separate files/directories, separate Docs/Slide decks, or separate Sheet tabs).
- Inherits workspace skills and MCP servers (`inheritMcp: true`), verifies its code/Workspace edits before returning, stays within its assigned scope, never spawns nested subagents, never mutates git state, never sends outbound emails/messages or deletes shared files/events unless the user explicitly asked for it, and emits `STATUS: ESCALATE` back to the main conversation if a task proves complex or fails twice.
- On **Remote Agents** (where local `agy plugin install` plugins don't sync), `rules/AGENTS.md` automatically bootstraps `helium-worker` once per conversation via `define_subagent` before invoking it on `Model: "flash"`.

*(Note: Antigravity subagent frontmatter and `invoke_subagent` accept abstract model tiers such as `flash`, while exact thinking-level pinning like `Neon High` lives in Antigravity's model selector.)*

## Usage

### Local (Antigravity App & CLI)
* **Validate locally:**
  ```bash
  agy plugin validate .
  ```
* **Install or refresh cleanly from GitHub:**
  ```bash
  agy plugin uninstall agy-configs
  agy plugin install https://github.com/amitkp57/agy-configs
  ```
  *(Or install from a local checkout with `agy plugin install .`.)*

### Remote Agents (Cloud Environments)
* **Projects with `amitkp57/agy-configs` attached as a GitHub repository resource:** Works automatically—`.agents/environment.json` runs `bash ./scripts/install-remote.sh` before Turn 1 to install `~/.gemini/AGENTS.md`, `~/.gemini/helium-worker-prompt.md`, and bundled skills.
* **Any other Remote Project (even without attaching `agy-configs`):** Add this under **Project Settings > Environment > Setup script** (`/home/antigravity/env-setup.sh`):
  ```bash
  set -euo pipefail
  if [ -d "$HOME/amitkp57/agy-configs" ]; then
    bash "$HOME/amitkp57/agy-configs/scripts/install-remote.sh"
  else
    [ -d "$HOME/.cache/agy-configs/.git" ] || git clone --depth 1 https://github.com/amitkp57/agy-configs.git "$HOME/.cache/agy-configs"
    git -C "$HOME/.cache/agy-configs" pull --ff-only || true
    bash "$HOME/.cache/agy-configs/scripts/install-remote.sh"
  fi
  ```
