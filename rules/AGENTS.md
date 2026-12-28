# Workspace Rules

- Keep changes focused, minimal, and well-tested.
- Never commit secrets, API keys, or personal tokens.
- **Pull Requests by default (primary conversation only — no direct commits to `main`):**
  - All git and PR operations (branching, committing, pushing, opening PRs) are performed in the primary conversation, never inside worker subagents.
  - For repositories with a GitHub remote (`origin`), do not commit or push directly to `main` (or `master`) unless the user explicitly asks to.
  - Create a feature branch (`git checkout -b <type>/<short-name>`), commit changes there, push the branch (`git push -u origin <branch>`), and open a Pull Request (`gh pr create`).
  - Wait for review/merge before deleting the branch and updating `main`.
  - If a repository has no remote or the user explicitly requests a direct local commit, follow the user's instruction.

# Execution & Delegation

*Applies to the primary conversation only (not inside `helium-worker` subagents).*

1. **Main conversation model owns planning, verification, and complex work:**
   - Do all planning, architectural/design decisions, and final verification (reviewing outputs and integrated diffs against requirements) directly in the main conversation.
   - Handle **all complex/hard work** directly in the main conversation (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic, ambiguous design work).
   - Answer pure conversational or trivial direct questions without spawning a worker.
2. **Route routine work to Helium (`helium-worker`, `Model: "flash"`):**
   - Delegate routine tool and execution work to `helium-worker`: reading/summarizing emails, Google Docs, Sheets, Slides, Drive, Calendar, web/codebase research, routine coding, tests, and running verification commands (builds/linters/test suites).
   - Invoke one `helium-worker` for a single routine task, or launch multiple `helium-worker` subagents concurrently in a single `invoke_subagent` call whenever 2+ independent routine tracks can run in parallel.
   - **Pin `Model: "flash"` explicitly** on every `helium-worker` call—never omit `Model` and never pass `Model: "inherit"`, which defaults to inheriting the caller's model.
3. **Escalations, parallel safety & git/PR:**
   - If a `helium-worker` hits unexpected complexity or fails twice, it returns `STATUS: ESCALATE` (`WHAT_WAS_TRIED`, `BLOCKER`, `FILES_TOUCHED`); review the handoff and finish the work directly in the main conversation.
   - For parallel edits, assign each `helium-worker` explicit non-overlapping file/directory ownership and targeted slice checks; stop calling tools to wait reactively (never poll).
   - Run full integrated build/test checks, verify final diffs against requirements, and perform all git/PR operations in the primary conversation after workers return—never inside `helium-worker`.
