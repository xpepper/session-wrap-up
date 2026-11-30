#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:-/tmp/eval-session-5}"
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
Node.js 20, Vitest, PostgreSQL.
EOF

cat > package.json <<'EOF'
{
  "name": "orders-api",
  "scripts": {
    "test": "vitest",
    "db:seed": "node scripts/seed.js"
  }
}
EOF

cat > README.md <<'EOF'
# orders-api

Orders service.
EOF

cat > src/app.js <<'EOF'
export function health() {
  return "ok";
}
EOF

git add .
git commit -q -m "initial project setup"

cat > README.md <<'EOF'
# orders-api

Orders service.

## Database

Seed local data with `npm run db:seed`.
EOF

git add README.md
git commit -q -m "docs: document db:seed command in README"

echo "TODO-retrospective.md" >> .git/info/exclude

cat > TODO-retrospective.md <<'EOF'
# Retrospective Notes

- [2026-11-25] [new] Running `npx vitest` hangs in watch mode unless `--run` is passed; always pass `--run`.
- [2026-11-20] [new] Document the database seed command in README.md.
EOF
