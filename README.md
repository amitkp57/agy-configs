# agy-configs

Personal Antigravity customizations: workspace rules, parallel Helium/Neon worker subagents, a read-only code reviewer, and reusable skills.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Parallel worker & specialist subagents (.md)
│   ├── helium-worker.md           # Default parallel worker (model: flash / Helium High class)
│   ├── neon-worker.md             # Complex parallel & escalation worker (model: pro / Neon High class)
│   └── code-reviewer.md           # Read-only diff/code review subagent
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace, PR workflow, and parallel-execution rules
```

## Recommended Antigravity Setup & Workflow

### 1. Built-in Orchestrator (Main Conversation)
Configure Antigravity's built-in **Orchestrator** once in **Settings > Models > Orchestrator Settings** (App) or via `/model` → `Orchestrator` → `Tab` (CLI):
- **Planner:** `Gemini Neon (High)`
- **Executor:** `Gemini Helium (High)`

Use the **main conversation** by default for single-track, sequential, tightly coupled, or quick tasks. For single-thread tasks where every intermediate step needs maximum reasoning depth, switch directly to standalone **`Gemini Neon (High)`**.

### 2. Parallel Workers (Only When Concurrency Speeds Up Execution)
When a task divides cleanly into 2+ independent tracks (disjoint files/modules, parallel investigations, or independent test/fix slices), the main conversation dispatches subagents concurrently via `invoke_subagent`:
- **`helium-worker`** (`model: flash`): Default fast parallel worker for well-scoped independent work.
- **`neon-worker`** (`model: pro`): Complex parallel worker for hard independent slices (cross-module refactors, subtle concurrency/state bugs, security-sensitive logic) and automatic handoff if a `helium-worker` returns `STATUS: ESCALATE`.
- **`code-reviewer`** (`model: inherit`): Read-only fresh-context diff reviewer.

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
