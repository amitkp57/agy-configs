# Workspace Rules

- Keep changes focused, minimal, and well-tested.
- Never commit secrets, API keys, or personal tokens.
- **Pull Requests by default (primary conversation only — no direct commits to `main`):**
  - All git and PR operations (branching, committing, pushing, opening PRs) are performed in the primary conversation (by its Helium executor), never inside worker subagents.
  - For repositories with a GitHub remote (`origin`), do not commit or push directly to `main` (or `master`) unless the user explicitly asks to.
  - Create a feature branch (`git checkout -b <type>/<short-name>`), commit changes there, push the branch (`git push -u origin <branch>`), and open a Pull Request (`gh pr create`).
  - Wait for review/merge before deleting the branch and updating `main`.
  - If a repository has no remote or the user explicitly requests a direct local commit, follow the user's instruction.

# Execution, Delegation & Parallel Workers

*Applies to the primary conversation only (not inside `helium-worker` or `code-reviewer` subagents).*

- **Role split (Built-in Orchestrator: Neon High planner + Helium High executor):**
  - **Neon High (main conversation planner / standalone):** Planning, architectural decisions, reviewing/verifying the final integrated diff, and all complex/hard coding tasks.
  - **Helium (main conversation executor / `helium-worker`):** All default day-to-day execution—routine coding, tests, running verification commands (builds/linters/test suites), git/PR operations, and well-scoped parallel slices.
- **Keep single-track and complex/Neon work in the main conversation:** Handle single-track, sequential, tightly coupled, quick, read-only, and **all complex/hard tasks** (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic) directly in the main conversation. Do not spawn `helium-worker` for a single isolated task or for complex work.
- **Fan out to parallel `helium-worker` (`flash`) subagents only when it speeds up execution:** When well-scoped, routine work splits cleanly into 2+ independent tracks (disjoint files/modules, parallel codebase investigations, or independent test/fix slices), launch `helium-worker` subagents concurrently in a single `invoke_subagent` call.
- **Escalations return to the main conversation:** If a `helium-worker` returns `STATUS: ESCALATE`, review the handoff (`WHAT_WAS_TRIED`, `BLOCKER`, `FILES_TOUCHED`, and current `git diff`) and finish the work directly in the main conversation.
- **Preserve subagent model tiers:** When calling `invoke_subagent`, omit `Model` (or pass `flash` for `helium-worker` and `pro` for `code-reviewer`)—do not pass `Model: "inherit"`, which can override the agent's configured tier.
- **Parallel safety, verification & integration:** Assign each `helium-worker` explicit, non-overlapping file/directory ownership and targeted slice checks; stop calling tools to wait reactively (never poll). After workers return, run full integrated build/test commands in the main conversation (Helium executor), have the Neon planner (or `code-reviewer` on `pro` for high-risk/complex changes) verify the final diff against requirements, and then handle git/PR operations.
