#!/usr/bin/env bash
set -euo pipefail

# Installs agy-configs rules, skills, and helium-worker prompt template into an
# Antigravity Remote Agents cloud environment (idempotent, non-interactive).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
HOME_DIR="${HOME:-/home/antigravity}"

# 1. Global rule (~/.gemini/AGENTS.md loads automatically across all dirs in Remote Agents)
mkdir -p "${HOME_DIR}/.gemini"
install -m 0644 "${REPO_ROOT}/rules/AGENTS.md" "${HOME_DIR}/.gemini/AGENTS.md"

# 2. Subagent prompt reference for define_subagent bootstrap on Remote Agents.
# Do NOT place helium-worker.md in ~/.gemini/config/agents or ~/.agents/agents on
# Remote Agents: cloud sessions don't enable disk .md subagents for invoke_subagent,
# and files there block define_subagent(name: "helium-worker") with a name collision.
rm -f "${HOME_DIR}/.gemini/config/agents/helium-worker.md" "${HOME_DIR}/.agents/agents/helium-worker.md"
install -m 0644 "${REPO_ROOT}/agents/helium-worker.md" "${HOME_DIR}/.gemini/helium-worker-prompt.md"

# 3. Bundled skills (discovered in Remote Agents under /home/antigravity/.agents/skills/)
if [ -d "${REPO_ROOT}/skills" ]; then
  mkdir -p "${HOME_DIR}/.gemini/config/skills" "${HOME_DIR}/.agents/skills"
  for skill_dir in "${REPO_ROOT}/skills"/*; do
    [ -d "${skill_dir}" ] || continue
    skill_name="$(basename "${skill_dir}")"
    rm -rf "${HOME_DIR}/.gemini/config/skills/${skill_name}" "${HOME_DIR}/.agents/skills/${skill_name}"
    cp -R "${skill_dir}" "${HOME_DIR}/.gemini/config/skills/${skill_name}"
    cp -R "${skill_dir}" "${HOME_DIR}/.agents/skills/${skill_name}"
  done
fi
