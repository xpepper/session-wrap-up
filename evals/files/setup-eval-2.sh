#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:-/tmp/eval-session-2}"
rm -rf "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/scripts"
cd "$PROJECT_DIR"

git init -q
git config user.email "test@test.com"
git config user.name "Test"
git config commit.gpgsign false

cat > CLAUDE.md <<'EOF'
# Project Instructions

## Stack
Node.js 20, Express, PostgreSQL.

## Development
- Run `npm run lint` before every commit; CI rejects commits that skip linting.
- Run `npm test` before opening a PR.
EOF

cat > README.md <<'EOF'
# my-app

# Deploy notes
EOF

cat > package.json <<'EOF'
{
  "name": "my-app",
  "scripts": {
    "start": "node src/index.js",
    "test": "jest",
    "lint": "eslint src/"
  }
}
EOF

git add .
git commit -q -m "initial project setup"

cat > scripts/deploy.sh <<'EOF'
#!/bin/bash
npm run lint
npm test
git push origin main
ssh deploy@prod "cd /app && git pull && npm install && pm2 restart app"
EOF
chmod +x scripts/deploy.sh

git add .
git commit -q -m "add deploy script"
