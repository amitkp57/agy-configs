# agy-configs

Personal Antigravity customizations: workspace rules, parallel Helium/Neon worker subagents, a read-only code reviewer, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Worker & specialist subagents (.md)
│   ├── helium-worker.md           # Default parallel worker (model: flash / Helium High class)
│   ├── neon-worker.md             # Complex coding & escalation worker (model: pro / Neon High class)
│   └── code-reviewer.md           # Read-only diff/code reviewer & verifier (model: pro / Neon High class)
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace, PR workflow, and execution rules
```

## Recommended Antigravity Setup & Workflow

### 1. Built-in Orchestrator (Main Conversation)
Configure Antigravity's built-in **Orchestrator** once in **Settings > Models > Orchestrator Settings** (App) or via `/model` → `Orchestrator` → `Tab` (CLI):
- **Planner:** `Gemini Neon (High)` — owns planning, architectural decisions, and reviewing/verifying the final diff.
- **Executor:** `Gemini Helium (High)` — owns all default day-to-day execution (routine coding, tests, running verification commands, and git/PR operations).

Default to the **main conversation** for single-track, sequential, tightly coupled, quick, or read-only tasks.

### 2. Workers & Independent Verification
- **`helium-worker`** (`model: flash`): Default fast parallel worker—dispatched concurrently only when 2+ independent tracks speed up execution.
- **`neon-worker`** (`model: pro`): Reserved strictly for complex coding / hard tasks (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic)—either as a parallel slice, a single hard implementation task, or an escalation from `helium-worker` (`STATUS: ESCALATE`).
- **`code-reviewer`** (`model: pro`): Read-only fresh-context diff reviewer and verifier on the frontier tier.

Workers stay within assigned files, run slice-scoped checks, and never mutate git state—the main conversation (Helium executor) runs integrated verification commands and handles all git/PR operations.

*(Note: Antigravity subagent frontmatter accepts abstract model tiers—`flash` / `pro`—while exact thinking-level pinning such as `Neon High` and `Helium High` lives in Antigravity's built-in Orchestrator Settings.)*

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
