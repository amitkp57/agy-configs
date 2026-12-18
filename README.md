# agy-configs

Personal Antigravity customizations: workspace rules, role-focused specialist subagents, and reusable skills.

Model orchestration and escalation are handled natively by Antigravity's built-in **Orchestrator** mode, standalone lightweight models (**Gemini Helium** / **Gemini 4 Hydrogen**), and built-in multi-agent commands (`/swarm`, `/boost`, `/run-workflow`) rather than custom model-wrapper subagents.

## Structure

```text
agy-configs/
├── plugin.json                    # Plugin manifest
├── agents/                        # Role-focused specialist subagents (.md)
│   └── code-reviewer.md           # Read-only diff/code review subagent
├── skills/
│   └── repo-audit/SKILL.md        # Repository health check skill (/repo-audit)
└── rules/
    └── AGENTS.md                  # Always-on workspace & PR workflow rules
```

## Recommended Day-to-Day Workflow

- **Default (everyday feature work & multi-file debugging):** Built-in **Orchestrator** (e.g., `Gemini 4 Neon` or `Gemini 4 Carbon` planner + `Gemini Helium` or `Gemini 4 Hydrogen` executor).
- **Trivial / mechanical tasks (zero planner overhead):** Standalone **Gemini Helium** or **Gemini 4 Hydrogen** at `Low` / `Medium` thinking level.
- **Parallel tracks / stubborn bugs / batch checks:** Built-in `/swarm`, `/boost`, or `/run-workflow`.
- **Fresh-eyes code review:** Delegate to the bundled `code-reviewer` subagent.

## Usage

* **Validate locally (Antigravity CLI):**
  ```bash
  agy plugin validate --strict .
  ```
* **Install from GitHub:**
  ```bash
  agy plugin install https://github.com/amitkp57/agy-configs
  ```
* **Install or refresh from a local checkout:**
  ```bash
  agy plugin install .
  ```
  *(Re-running `agy plugin install <path>` stages the updated plugin cleanly and avoids stale files left behind by manual copies.)*
