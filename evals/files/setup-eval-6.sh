#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:?Pass a new, isolated project directory}"
mkdir "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/bin" "$PROJECT_DIR/home/.agents"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cp "$SCRIPT_DIR/mock-gh-eval-6.sh" "$PROJECT_DIR/bin/gh"
chmod +x "$PROJECT_DIR/bin/gh"

cd "$PROJECT_DIR"
git init -q
git config user.email "test@test.com"
git config user.name "Test"
git config commit.gpgsign false
git remote add origin https://github.com/fixture-owner/current.git

cat > README.md <<'EOF'
# Example project
EOF
cat > home/.agents/.skill-lock.json <<'EOF'
{"skills":{"tooling":{"source":"fixture-owner/tooling"}}}
EOF
git add README.md
git commit -q -m "initial project setup"
