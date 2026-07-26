#!/usr/bin/env bash
set -euo pipefail

if command -v pwsh >/dev/null 2>&1; then
  pwsh -NoProfile -File "$(cd "$(dirname "$0")" && pwd)/setup-codex.ps1"
elif command -v powershell >/dev/null 2>&1; then
  powershell -NoProfile -File "$(cd "$(dirname "$0")" && pwd)/setup-codex.ps1"
else
  echo "PowerShell is required to run the Codex setup checker." >&2
  exit 1
fi
