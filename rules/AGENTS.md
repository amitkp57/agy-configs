# Workspace Rules

- Keep changes focused, minimal, and well-tested.
- Never commit secrets, API keys, or personal tokens.
- **Pull Requests by default (no direct commits to `main`):**
  - For repositories with a GitHub remote (`origin`), do not commit or push directly to `main` (or `master`) unless the user explicitly asks to.
  - Create a feature branch (`git checkout -b <type>/<short-name>`), commit changes there, push the branch (`git push -u origin <branch>`), and open a Pull Request (`gh pr create`).
  - Wait for review/merge before deleting the branch and updating `main`.
  - If a repository has no remote or the user explicitly requests a direct local commit, follow the user's instruction.
