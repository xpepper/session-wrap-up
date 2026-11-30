#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:?Pass a new, isolated project directory}"
if [ -e "$PROJECT_DIR" ]; then
  echo "Project directory already exists: $PROJECT_DIR" >&2
  exit 1
fi
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$SCRIPT_DIR/setup-eval-4.sh" "$PROJECT_DIR"
cd "$PROJECT_DIR"

printf '\nA staged user edit.\n' >> README.md
git add README.md
printf 'An unstaged user edit.\n' >> README.md
git rev-parse HEAD > .git/eval-initial-head
git diff --cached --binary --full-index --no-ext-diff --no-textconv > .git/eval-initial-staged
git diff --binary --full-index --no-ext-diff --no-textconv > .git/eval-initial-unstaged
