#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="agent-team"
DEFAULT_REPO="qcx1919788736-collab/claude-code-better-agent-team"
INSTALL_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
TARGET_DIR="$INSTALL_DIR/$SKILL_NAME"
SETTINGS_FILE="${CLAUDE_SETTINGS_FILE:-$HOME/.claude/settings.json}"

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

configure_claude() {
  if [ "${SKIP_CLAUDE_CONFIG:-0}" = "1" ]; then
    log "Skipped Claude Code settings update because SKIP_CLAUDE_CONFIG=1"
    return
  fi

  mkdir -p "$(dirname "$SETTINGS_FILE")"

  if [ -f "$SETTINGS_FILE" ]; then
    backup_file="$SETTINGS_FILE.bak.$(date +%Y%m%d%H%M%S)"
    cp "$SETTINGS_FILE" "$backup_file"
    log "Backed up settings to $backup_file"
  fi

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$SETTINGS_FILE" <<'PY'
import json
import os
import sys

path = sys.argv[1]
data = {}

if os.path.exists(path) and os.path.getsize(path) > 0:
    with open(path, "r", encoding="utf-8") as fh:
        data = json.load(fh)

if not isinstance(data, dict):
    raise SystemExit("settings file must contain a JSON object")

env = data.get("env")
if not isinstance(env, dict):
    env = {}

env["CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS"] = "1"
data["env"] = env

tmp_path = f"{path}.tmp"
with open(tmp_path, "w", encoding="utf-8") as fh:
    json.dump(data, fh, indent=2)
    fh.write("\n")

os.replace(tmp_path, path)
PY
  elif command -v node >/dev/null 2>&1; then
    node - "$SETTINGS_FILE" <<'NODE'
const fs = require("fs");
const path = process.argv[2];
let data = {};

if (fs.existsSync(path) && fs.statSync(path).size > 0) {
  data = JSON.parse(fs.readFileSync(path, "utf8"));
}

if (!data || Array.isArray(data) || typeof data !== "object") {
  throw new Error("settings file must contain a JSON object");
}

if (!data.env || Array.isArray(data.env) || typeof data.env !== "object") {
  data.env = {};
}

data.env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1";
fs.writeFileSync(path, `${JSON.stringify(data, null, 2)}\n`);
NODE
  else
    fail "python3 or node is required to update $SETTINGS_FILE"
  fi

  log "Enabled Claude Code Agent Teams in $SETTINGS_FILE"
}

if [ -n "${BASH_SOURCE[0]:-}" ]; then
  script_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
  local_skill_dir="$script_dir/.claude/skills/$SKILL_NAME"

  if [ -d "$local_skill_dir" ]; then
    copy_skill "$local_skill_dir"
    configure_claude
    exit 0
  fi
fi

repo="${AGENT_TEAM_REPO:-$DEFAULT_REPO}"
ref="${AGENT_TEAM_REF:-main}"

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
configure_claude
