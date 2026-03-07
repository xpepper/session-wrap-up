#!/bin/bash
# Sets up a Node.js project simulating a session where:
# - A deploy script was added
# - The agent tried to commit without running lint and the user corrected it
set -e

PROJECT_DIR="${1:-/tmp/eval-session-1}"
rm -rf "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/scripts"
cd "$PROJECT_DIR"

git init -q
git config user.email "test@test.com"
git config user.name "Test"

cat > CLAUDE.md << 'EOF'
# Project Instructions

## Stack
Node.js 20, Express, PostgreSQL.

## Development
- Run `npm test` before opening a PR.
EOF

cat > package.json << 'EOF'
{
  "name": "my-app",
  "scripts": {
    "start": "node src/index.js",
    "test": "jest",
    "lint": "eslint src/"
  }
}
EOF

cat > README.md << 'EOF'
# my-app

A simple Express API.

## Setup
npm install

## Running
npm start
EOF

git add .
git commit -q -m "initial project setup"

# Simulate this session's work: add a deploy script
cat > scripts/deploy.sh << 'EOF'
#!/bin/bash
# Deploy to production
npm run lint
npm test
git push origin main
ssh deploy@prod "cd /app && git pull && npm install && pm2 restart app"
EOF
chmod +x scripts/deploy.sh
git add .
git commit -q -m "add deploy script"

echo "Project set up at $PROJECT_DIR"
