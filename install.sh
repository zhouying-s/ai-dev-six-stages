#!/usr/bin/env bash
# Install the ai-dev-six-stages Agent Skill into a coding-agent harness.
# Only copies local Markdown files; no network access, no execution of remote code.
set -euo pipefail

NAME="ai-dev-six-stages"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/skills/$NAME"
HARNESS="workbuddy"
SCOPE="user"
TARGET=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  -h, --harness NAME   Target harness (see --list). Default: workbuddy
  -s, --scope SCOPE    user | project. Default: user
  -t, --target DIR     Custom parent directory; overrides --harness/--scope
      --source DIR     Source skill directory (default: ./skills/ai-dev-six-stages)
      --dry-run        Print what would be copied without writing
      --list           List supported harnesses and their install paths
      --help           Show this help

Examples:
  ./install.sh --harness claude-code --scope project
  ./install.sh --harness codex --dry-run
  ./install.sh --target ~/.agents/skills
EOF
}

HARNESS_LIST="workbuddy claude-code codex copilot cursor gemini antigravity windsurf opencode amp agents"

resolve_parent() {
  local h="$1" scope="$2"
  case "$h:$scope" in
    workbuddy:user)      echo "$HOME/.workbuddy/skills" ;;
    workbuddy:project)   echo ".workbuddy/skills" ;;
    claude-code:user)    echo "$HOME/.claude/skills" ;;
    claude-code:project) echo ".claude/skills" ;;
    codex:user)          echo "$HOME/.codex/skills" ;;
    codex:project)       echo ".agents/skills" ;;
    copilot:user)        echo "$HOME/.copilot/skills" ;;
    copilot:project)     echo ".github/skills" ;;
    cursor:user)         echo "$HOME/.cursor/skills" ;;
    cursor:project)      echo ".cursor/skills" ;;
    gemini:user)         echo "$HOME/.gemini/skills" ;;
    gemini:project)      echo ".gemini/skills" ;;
    antigravity:user)    echo "$HOME/.gemini/config/skills" ;;
    antigravity:project) echo ".agents/skills" ;;
    windsurf:user)       echo "$HOME/.codeium/windsurf/skills" ;;
    windsurf:project)    echo ".windsurf/skills" ;;
    opencode:user)       echo "$HOME/.config/opencode/skill" ;;
    opencode:project)    echo ".opencode/skill" ;;
    amp:user)            echo "$HOME/.config/agents/skills" ;;
    amp:project)         echo ".agents/skills" ;;
    agents:user)         echo "$HOME/.agents/skills" ;;
    agents:project)      echo ".agents/skills" ;;
    *) echo "" ;;
  esac
}

list_harnesses() {
  printf "%-14s %-46s %s\n" "HARNESS" "USER" "PROJECT"
  for h in $HARNESS_LIST; do
    printf "%-14s %-46s %s\n" "$h" "$(resolve_parent "$h" user)" "$(resolve_parent "$h" project)"
  done
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--harness) HARNESS="${2:-}"; shift 2 ;;
    -s|--scope)   SCOPE="${2:-}"; shift 2 ;;
    -t|--target)  TARGET="${2:-}"; shift 2 ;;
    --source)     SOURCE="${2:-}"; shift 2 ;;
    --dry-run)    DRY_RUN=1; shift ;;
    --list)       list_harnesses; exit 0 ;;
    --help)       usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [ ! -f "$SOURCE/SKILL.md" ]; then
  echo "Error: SKILL.md not found in source dir: $SOURCE" >&2
  exit 1
fi

if [ "$SCOPE" != "user" ] && [ "$SCOPE" != "project" ]; then
  echo "Error: --scope must be user or project" >&2; exit 1
fi

PARENT="$TARGET"
if [ -z "$PARENT" ]; then
  PARENT="$(resolve_parent "$HARNESS" "$SCOPE")"
fi
if [ -z "$PARENT" ]; then
  echo "Error: unknown harness '$HARNESS'. Run ./install.sh --list" >&2
  exit 1
fi

DEST="$PARENT/$NAME"
echo "Source : $SOURCE"
echo "Target : $DEST"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] Files that would be copied:"
  (cd "$SOURCE" && find . -type f | sort | sed 's|^\./|  |')
  echo "[dry-run] No files written."
  exit 0
fi

if [ -d "$DEST" ]; then
  echo "Note: target exists; same-named files will be overwritten (update)."
fi

mkdir -p "$DEST"
cp -R "$SOURCE/." "$DEST/"
echo "Installed to: $DEST"
echo "Restart the agent session (or reload the window) to let it discover the skill."
