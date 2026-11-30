#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:-/tmp/eval-session-4}"
rm -rf "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/src"
cd "$PROJECT_DIR"

git init -q
git config user.email "test@test.com"
git config user.name "Test"
git config commit.gpgsign false

cat > CLAUDE.md <<'EOF'
# Project Instructions

## Stack
TypeScript, Vite, Markdown exercises.

## Development
- Run `npm test` before opening a PR.
EOF

cat > package.json <<'EOF'
{
  "name": "physics-trainer",
  "scripts": {
    "dev": "vite",
    "test": "vitest --run",
    "lint": "eslint src/"
  }
}
EOF

cat > README.md <<'EOF'
# physics-trainer

Study app for Physics 2 exercises.
EOF

cat > PLAN.md <<'EOF'
# Plan

- [x] Step 1: Add Exercise 1 (Gauss law)
- [ ] Step 2: Add Exercise 2 (Electrostatic potential) with SVG figures
EOF

git add .
git commit -q -m "initial project setup"

git checkout -q -b feat/exercise-1

cat > src/exercise1.md <<'EOF'
# Exercise 1: Gauss Law

Compute the electric field of a uniformly charged sphere.
EOF

git add .
git commit -q -m "feat: add exercise 1"
