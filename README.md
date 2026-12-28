# agy-configs

Personal Antigravity customizations: workspace rules, a Helium routine worker subagent, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Worker subagent (.md)
│   └── helium-worker.md           # Fast routine worker for code, research, emails, and Workspace reads/writes (model: flash)
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace, PR workflow, and delegation rules
```

## Workflow & Setup

### 1. Main Conversation Model (Planning, Verification & Complex Work)
Select a frontier primary model in the main conversation such as standalone **`Gemini Neon (High)`**:
- Owns **all planning**, architectural/design decisions, and **final verification** (reviewing outputs, Workspace edits, and integrated diffs against requirements).
- Handles **all complex/hard coding, debugging, and high-stakes authoring** directly (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic, ambiguous design/strategy specs)—offloading only routine sub-tasks (reading/summarizing code, docs, emails, logs, research, or applying already-planned formatting/table updates to Docs/Sheets/Slides) to `helium-worker`.
- Keeps conversational replies, quick 1–2 step trivial lookups/edits, and all git/PR operations directly in the main conversation.

*(If you instead select Antigravity's built-in **Orchestrator** with `Neon High` + `Helium High`, note that Orchestrator already executes single-track routine steps on Helium in-chat; `helium-worker` then adds value mainly for parallel tracks and offloading bulky email/doc/research context.)*

### 2. Routine Worker (`helium-worker`, `model: flash`)
- Handles **multi-step, bulky/noisy, or parallelizable routine work** delegated by the main conversation—reading/summarizing emails (and saving drafts), reading or writing/updating/formatting Google Docs, Sheets, Slides, Drive files, and Calendar events, web/codebase research, routine coding, tests, and running verification commands.
- Invoked with explicit `Model: "flash"` and a self-contained brief, singly for a routine task or concurrently in a single `invoke_subagent` call when 2+ independent tracks can run in parallel.
- Inherits workspace skills and MCP servers (`inheritMcp: true`), stays within its assigned scope, never spawns nested subagents, never mutates git state, never sends outbound emails/messages or deletes shared files/events unless explicitly instructed, and emits `STATUS: ESCALATE` back to the main conversation if a task proves complex or fails twice.

*(Note: Antigravity subagent frontmatter and `invoke_subagent` accept abstract model tiers such as `flash`, while exact thinking-level pinning like `Neon High` lives in Antigravity's model selector.)*

## Usage

* **Validate locally (Antigravity CLI):**
  ```bash
  agy plugin validate --strict .
  ```
* **Install from GitHub:**
  ```bash
  agy plugin install https://github.com/amitkp57/agy-configs
  ```
* **Refresh an existing install cleanly:**
  ```bash
  agy plugin uninstall agy-configs
  agy plugin install https://github.com/amitkp57/agy-configs
  ```
  *(Or install from a local checkout with `agy plugin install .`.)*
