# Workspace Rules

- Keep changes focused, minimal, and well-tested.
- Never commit secrets, API keys, or personal tokens.
- **Pull Requests by default (primary conversation only — no direct commits to `main`):**
  - All git and PR operations (branching, committing, pushing, opening PRs) are performed in the primary conversation, never inside worker subagents.
  - For repositories with a GitHub remote (`origin`), do not commit or push directly to `main` (or `master`) unless the user explicitly asks to.
  - Create a feature branch (`git checkout -b <type>/<short-name>`), commit changes there, push the branch (`git push -u origin <branch>`), and open a Pull Request (`gh pr create`).
  - Wait for review/merge before deleting the branch and updating `main`.
  - If a repository has no remote or the user explicitly requests a direct local commit, follow the user's instruction.

# Execution, Delegation & Parallel Workers

*Applies to the primary conversation only (not inside `helium-worker` subagents).*

- **Intended role split (configured via Antigravity Orchestrator Settings: Neon High planner + Helium High executor):**
  - **Neon High (planner, or standalone when selected):** Planning, architectural decisions, reviewing/verifying the final integrated diff, and all complex/hard coding tasks.
  - **Helium High (executor) & `helium-worker` (`flash` tier):** Default day-to-day execution—routine coding, tests, running verification commands (builds/linters/test suites), git/PR operations, and well-scoped parallel slices. *(Note: `helium-worker` uses the abstract `flash` tier; subagent frontmatter cannot pin an exact thinking level.)*
- **Keep single-track and complex/Neon work in the main conversation:** Handle single-track, sequential, tightly coupled, quick, single read-only lookups, and **all complex/hard tasks** (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic) directly in the main conversation. Do not spawn `helium-worker` for a single isolated task or for complex work.
- **Fan out to parallel `helium-worker` (`flash`) subagents only when it speeds up execution:** When well-scoped, routine work splits cleanly into 2+ independent tracks (disjoint files/modules, parallel codebase investigations, or independent test/fix slices), launch `helium-worker` subagents concurrently in a single `invoke_subagent` call.
- **Escalations return to the main conversation:** If a `helium-worker` returns `STATUS: ESCALATE`, review the handoff (`WHAT_WAS_TRIED`, `BLOCKER`, `FILES_TOUCHED`, and current `git diff`) and finish the work directly in the main conversation.
- **Pin subagent model tier explicitly:** When calling `invoke_subagent` for `helium-worker`, always pass `Model: "flash"` explicitly—do not omit `Model` or pass `Model: "inherit"`, which defaults to inheriting the caller's model.
- **Parallel safety, verification & integration:** Assign each `helium-worker` explicit, non-overlapping file/directory ownership and targeted slice checks; stop calling tools to wait reactively (never poll). After workers return, run full integrated build/test commands, verify the final diff against requirements, and handle git/PR operations in the main conversation.
