# agy-configs

Personal Antigravity customizations: workspace rules, a Helium routine worker subagent, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Worker subagent (.md)
│   └── helium-worker.md           # Fast routine worker for code, research, emails, docs (model: flash)
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace, PR workflow, and delegation rules
```

## Workflow & Setup

### 1. Main Conversation Model (Planning, Verification & Complex Work)
Use your preferred primary model in the main conversation (for example, `Gemini Neon (High)`, or Antigravity's built-in **Orchestrator** configured with `Gemini Neon (High)` planner + `Gemini Helium (High)` executor):
- Owns **all planning**, architectural/design decisions, and **final verification** (reviewing outputs and integrated diffs against requirements).
- Handles **all complex/hard work** directly (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic).
- Handles final integrated build/test checks and all git/PR operations.

### 2. Routine Worker (`helium-worker`, `model: flash`)
- Handles **routine work** delegated by the main conversation—reading/summarizing emails, Google Docs, Sheets, Slides, Drive, Calendar, web/codebase research, routine coding, tests, and running verification commands.
- Invoked with explicit `Model: "flash"`, singly for a routine task or concurrently in a single `invoke_subagent` call when 2+ independent tracks can run in parallel.
- Inherits workspace skills and MCP servers (`inheritMcp: true`), stays within its assigned scope, never spawns nested subagents, never mutates git state, and emits `STATUS: ESCALATE` back to the main conversation if a task proves complex or fails twice.

*(Note: Antigravity subagent frontmatter and `invoke_subagent` accept abstract model tiers such as `flash`, while exact thinking-level pinning like `Neon High` and `Helium High` lives in Antigravity's model selector / Orchestrator Settings.)*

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
