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
   - Do all planning, architectural/design decisions, and final verification (reviewing worker summaries/outputs and integrated code diffs against requirements; spot-read live Docs/Sheets directly only when high-stakes or ambiguous) directly in the main conversation.
   - Handle **all complex/hard implementation, debugging, and high-stakes authoring** directly in the main conversation (cross-module refactors, subtle concurrency/state bugs, deep edge cases, security-sensitive logic, ambiguous design/strategy specs). During a complex task, **only routine sub-tasks** (reading/summarizing code, docs, emails, logs, codebase/web research, or applying already-planned formatting/table updates to Docs/Sheets/Slides) may go to `helium-worker`—never delegate the complex coding, design, or authoring decisions themselves.
   - Keep conversational replies and quick 1–2 step trivial lookups/edits directly in the main conversation without spawning a worker.
2. **Route routine work to Helium (`helium-worker`, `Model: "flash"`):**
   - Delegate multi-step, bulky/noisy, or parallelizable routine work to `helium-worker`: reading/summarizing emails, reading or writing/updating/formatting Google Docs, Sheets, Slides, Drive files, and Calendar events (plus saving email drafts), web/codebase research, routine coding, tests, and running verification commands (builds/linters/test suites).
   - Invoke one `helium-worker` for a single routine task, or launch multiple `helium-worker` subagents concurrently in a single `invoke_subagent` call whenever 2+ independent routine tracks can run in parallel.
   - Because subagents have no chat history, pass a self-contained brief with exact IDs/URLs/paths, content/formatting instructions, scope constraints, and expected output (only authorize sending outbound emails/messages or deleting shared items in the brief when the user explicitly asked for it).
   - **Pin `Model: "flash"` explicitly** on every `helium-worker` call—never omit `Model` and never pass `Model: "inherit"`, which defaults to inheriting the caller's model.
   - **Remote Agents bootstrap:** If `helium-worker` is not pre-registered in the session's available subagents (such as on Remote Agents), register it once per conversation via `define_subagent` (`name: "helium-worker"`, `enable_write_tools: true`, `enable_mcp_tools: true`, `enable_subagent_tools: false`, using `~/.gemini/helium-worker-prompt.md` if present—or enforcing: stay in assigned scope, no nested subagents, no git mutations, no outbound sends/deletes unless explicitly authorized in brief, verify code/Workspace edits before returning, and emit `STATUS: ESCALATE` after 2 failures or on unexpected complexity) before calling `invoke_subagent` with `Model: "flash"`.
3. **Escalations, parallel safety & git/PR:**
   - If a `helium-worker` hits unexpected complexity or fails twice, it returns `STATUS: ESCALATE` (`WHAT_WAS_TRIED`, `BLOCKER`, `FILES_TOUCHED`); review the handoff and finish the work directly in the main conversation.
   - For parallel edits, assign each `helium-worker` explicit non-overlapping ownership (separate files/directories, separate Docs/Slide decks, or separate Sheet tabs—never concurrent edits to the same Doc/deck or row-shifting edits on the same Sheet tab) and targeted slice checks; stop calling tools to wait reactively (never poll).
   - A single `helium-worker` runs full verification commands for its task; after **parallel** workers return, run the integrated build/test check (directly or via `helium-worker` if test fixes are needed), then verify the final diff against requirements and perform all git/PR operations in the primary conversation (never inside `helium-worker`).
