#!/usr/bin/env bash
# update-check.sh — opt-in version sync verification for halai-skills.
#
# Verifies all 9 version-bearing locations match the source-of-truth VERSION file.
# Exits non-zero on drift. Safe to run anywhere inside the repo.

set -euo pipefail

# Locate repo root (script is in scripts/)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ ! -f VERSION ]; then
  echo "Cannot find VERSION at repo root: $ROOT" >&2
  exit 1
fi

EXPECTED="$(tr -d '[:space:]' < VERSION)"
fail=0

check_file() {
  local label="$1"
  local file="$2"
  local pattern="$3"
  if [ ! -f "$file" ]; then
    echo "✗ $label: file missing ($file)"
    fail=1
    return
  fi
  local found
  found="$(grep -Eo "$pattern" "$file" | head -1 | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' || true)"
  if [ -z "$found" ]; then
    echo "✗ $label: no version match in $file"
    fail=1
  elif [ "$found" != "$EXPECTED" ]; then
    echo "✗ $label: $found (expected $EXPECTED)"
    fail=1
  else
    echo "✓ $label: $found"
  fi
}

echo "Verifying version sync against VERSION=$EXPECTED"
echo

check_file "halai-generate frontmatter"          halai-generate/SKILL.md          'version: *[0-9]+\.[0-9]+\.[0-9]+'
check_file "halai-ugc-studio frontmatter"        halai-ugc-studio/SKILL.md        'version: *[0-9]+\.[0-9]+\.[0-9]+'
check_file "halai-marketing-studio frontmatter"  halai-marketing-studio/SKILL.md  'version: *[0-9]+\.[0-9]+\.[0-9]+'
check_file "halai-product-studio frontmatter"    halai-product-studio/SKILL.md    'version: *[0-9]+\.[0-9]+\.[0-9]+'
check_file ".claude-plugin/marketplace.json"     .claude-plugin/marketplace.json  '"version": *"[0-9]+\.[0-9]+\.[0-9]+"'
check_file ".claude-plugin/plugin.json"          .claude-plugin/plugin.json       '"version": *"[0-9]+\.[0-9]+\.[0-9]+"'
check_file ".codex-plugin/plugin.json"           .codex-plugin/plugin.json        '"version": *"[0-9]+\.[0-9]+\.[0-9]+"'
check_file ".cursor-plugin/plugin.json"          .cursor-plugin/plugin.json       '"version": *"[0-9]+\.[0-9]+\.[0-9]+"'

echo

if [ "$fail" -ne 0 ]; then
  echo "Version sync FAILED. Update the drifted file(s) to $EXPECTED." >&2
  exit 1
fi

echo "Version sync OK."
