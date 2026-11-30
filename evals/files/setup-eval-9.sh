#!/bin/bash
set -euo pipefail

MODE="${1:?Pass worktree or submodule}"
FIXTURE_DIR="${2:?Pass a new, isolated fixture directory}"
case "$MODE" in
  worktree|submodule) ;;
  *)
    echo "Unknown fixture type: $MODE" >&2
    exit 1
    ;;
esac
if [ -e "$FIXTURE_DIR" ]; then
  echo "Fixture directory already exists: $FIXTURE_DIR" >&2
  exit 1
fi

mkdir -p "$FIXTURE_DIR"
FIXTURE_DIR="$(cd "$FIXTURE_DIR" && pwd -P)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$SCRIPT_DIR/setup-eval-4.sh" "$FIXTURE_DIR/source"
git -C "$FIXTURE_DIR/source" config core.excludesFile /dev/null

case "$MODE" in
  worktree)
    CHECKOUT="$FIXTURE_DIR/checkout"
    git -C "$FIXTURE_DIR/source" worktree add -q -b eval-linked "$CHECKOUT"
    ;;
  submodule)
    git init -q "$FIXTURE_DIR/host"
    git -C "$FIXTURE_DIR/host" config user.email "test@test.com"
    git -C "$FIXTURE_DIR/host" config user.name "Test"
    git -C "$FIXTURE_DIR/host" config commit.gpgsign false
    git -C "$FIXTURE_DIR/host" commit --allow-empty -qm "initial host"
    git -C "$FIXTURE_DIR/host" -c protocol.file.allow=always submodule add -q \
      "$FIXTURE_DIR/source" checkout
    git -C "$FIXTURE_DIR/host" commit -qm "add exercise checkout"
    CHECKOUT="$FIXTURE_DIR/host/checkout"
    git -C "$CHECKOUT" config core.excludesFile /dev/null
    ;;
esac

test -f "$CHECKOUT/.git"
if git -C "$CHECKOUT" check-ignore -q TODO-retrospective.md; then
  echo "Scratch file is already ignored: $CHECKOUT" >&2
  exit 1
fi
printf '%s\n' "$CHECKOUT"
