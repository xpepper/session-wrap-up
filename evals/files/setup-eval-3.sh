#!/bin/bash
# Sets up a project simulating a session where:
# - No meaningful code changes were made (only a minor comment fix)
# - No agent corrections happened
# - Expected outcome: skill reports "nothing significant to capture"
set -e

PROJECT_DIR="${1:-/tmp/eval-session-3}"
rm -rf "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/src"
cd "$PROJECT_DIR"

git init -q
git config user.email "test@test.com"
git config user.name "Test"

cat > CLAUDE.md << 'EOF'
# Project Instructions

## Stack
Go 1.22, standard library only.

## Conventions
- All exported functions must have godoc comments.
- Run `go test ./...` before committing.

## Deployment
Push to main triggers CI, which deploys to fly.io automatically.
EOF

cat > README.md << 'EOF'
# go-service

A simple Go HTTP service.

## Running
go run main.go
EOF

cat > src/main.go << 'EOF'
package main

import "fmt"

func main() {
    fmt.Println("hello")
}
EOF

git add .
git commit -q -m "initial setup"

# Simulate this session's work: only a trivial comment fix
cat > src/main.go << 'EOF'
package main

import "fmt"

// main is the entry point.
func main() {
    fmt.Println("hello")
}
EOF

git add .
git commit -q -m "fix: add godoc comment to main"

echo "Project set up at $PROJECT_DIR"
