#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="agent-team"
INSTALL_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
TARGET_DIR="$INSTALL_DIR/$SKILL_NAME"

log() {
  printf '%s\n' "$*"
}

fail() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

copy_skill() {
  local source_dir="$1"

  [ -f "$source_dir/SKILL.md" ] || fail "missing SKILL.md in $source_dir"
  [ -f "$source_dir/IMPLEMENTATION_GUIDE.md" ] || fail "missing IMPLEMENTATION_GUIDE.md in $source_dir"

  mkdir -p "$INSTALL_DIR"
  rm -rf "$TARGET_DIR"
  cp -R "$source_dir" "$TARGET_DIR"
  log "Installed $SKILL_NAME to $TARGET_DIR"
}

if [ -n "${BASH_SOURCE[0]:-}" ]; then
  script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
  local_skill_dir="$script_dir/.claude/skills/$SKILL_NAME"

  if [ -d "$local_skill_dir" ]; then
    copy_skill "$local_skill_dir"
    exit 0
  fi
fi

repo="${AGENT_TEAM_REPO:-}"
ref="${AGENT_TEAM_REF:-main}"

[ -n "$repo" ] || fail "AGENT_TEAM_REPO is required for curl installs, for example: AGENT_TEAM_REPO=qcx1919788736-collab/Claudecode-better-agentteam bash install.sh"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
  fail "curl or wget is required"
fi

downloaded=0
for ref_type in heads tags; do
  archive_url="https://github.com/$repo/archive/refs/$ref_type/$ref.tar.gz"
  log "Downloading $archive_url"

  if command -v curl >/dev/null 2>&1; then
    if curl -fsSL "$archive_url" -o "$tmp_dir/source.tar.gz"; then
      downloaded=1
      break
    fi
  elif wget -qO "$tmp_dir/source.tar.gz" "$archive_url"; then
    downloaded=1
    break
  fi
done

[ "$downloaded" -eq 1 ] || fail "could not download $repo@$ref as a branch or tag"

tar -xzf "$tmp_dir/source.tar.gz" -C "$tmp_dir"
downloaded_skill_dir="$(find "$tmp_dir" -type d -path "*/.claude/skills/$SKILL_NAME" -print -quit)"

[ -n "$downloaded_skill_dir" ] || fail "could not find .claude/skills/$SKILL_NAME in $repo@$ref"

copy_skill "$downloaded_skill_dir"
