# agy-configs

Personal Antigravity customizations: workspace rules, a parallel Helium worker subagent, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Parallel worker subagent (.md)
│   └── helium-worker.md           # Parallel worker for routine independent slices (model: flash)
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace, PR workflow, and execution rules
```

## Recommended Antigravity Setup & Workflow

### 1. Built-in Orchestrator (Main Conversation)
Configure Antigravity's built-in **Orchestrator** once in **Settings > Models > Orchestrator Settings** (App) or via `/model` → `Orchestrator` → `Tab` (CLI):
- **Planner:** `Gemini Neon (High)` — owns planning, architectural decisions, reviewing/verifying the final diff, and handling complex/hard work.
- **Executor:** `Gemini Helium (High)` — owns all default day-to-day execution (routine coding, tests, running verification commands, and git/PR operations).

Keep single-track, sequential, tightly coupled, quick, read-only, and **all complex/Neon-class work** directly in the **main conversation** (switch directly to standalone `Gemini Neon (High)` when every intermediate coding step needs maximum reasoning depth).

### 2. Parallel Workers
- **`helium-worker`** (`model: flash`): Dispatched concurrently only when 2+ independent, well-scoped routine tracks speed up execution. If a slice hits complexity or fails twice, it emits `STATUS: ESCALATE` back to the main conversation.

`helium-worker` stays within assigned files, runs slice-scoped checks, and never mutates git state—the main conversation (Helium executor) runs integrated verification commands and handles all git/PR operations, while the Neon planner verifies the final diff.

*(Note: Antigravity subagent frontmatter accepts abstract model tiers such as `flash`, while exact thinking-level pinning like `Neon High` and `Helium High` lives in Antigravity's built-in Orchestrator Settings.)*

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
