# Workspace Rules

- Keep changes focused, minimal, and well-tested.
- Never commit secrets, API keys, or personal tokens.
- **Pull Requests by default (no direct commits to `main`):**
  - For repositories with a GitHub remote (`origin`), do not commit or push directly to `main` (or `master`) unless the user explicitly asks to.
  - Create a feature branch (`git checkout -b <type>/<short-name>`), commit changes there, push the branch (`git push -u origin <branch>`), and open a Pull Request (`gh pr create`).
  - Wait for review/merge before deleting the branch and updating `main`.
  - If a repository has no remote or the user explicitly requests a direct local commit, follow the user's instruction.

# Execution & Parallel Workers

*Applies to the primary conversation only (not inside `helium-worker`, `neon-worker`, or `code-reviewer` subagents).*

- **Default to the main conversation:** Handle single-track, sequential, tightly coupled, quick, or read-only tasks directly in the main conversation (using Antigravity's built-in Orchestrator: **Neon High** planner + **Helium High** executor). Do not spawn a worker for a single isolated task unless you need fresh-context role isolation (such as `code-reviewer`).
- **Fan out to parallel workers when it speeds up execution:** When a task splits cleanly into 2+ independent tracks (disjoint files/modules, parallel codebase investigations, or independent test/fix slices), launch workers concurrently in a single `invoke_subagent` call:
  - **`helium-worker`** (`flash` tier — default parallel worker): Well-scoped implementation, tests, docs, boilerplate, and independent lookups.
  - **`neon-worker`** (`pro` tier — complex parallel worker): Complex independent slices (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic) and escalations when a `helium-worker` returns `STATUS: ESCALATE` (pass full handoff context and current diff).
- **Parallel safety & integration:** Assign each parallel worker explicit, non-overlapping file/directory ownership and a verification check; stop calling tools to wait reactively (never poll); then verify the integrated result (full checks / `git diff`) and handle git branching, commits, and PR creation in the main conversation.
