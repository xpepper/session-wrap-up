#!/bin/bash
set -euo pipefail

PROJECT_DIR="${1:-/tmp/eval-session-3}"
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
Go 1.22, standard library only.

## Conventions
- All exported functions must have godoc comments.
- Run `go test ./...` before committing.
EOF

cat > README.md <<'EOF'
# go-service

A simple Go HTTP service.

## Running
go run main.go
EOF

cat > src/main.go <<'EOF'
package main

import "fmt"

// main is the entry point.
func main() {
    fmt.Println("hello")
}
EOF

git add .
git commit -q -m "initial setup with documented conventions"

git commit --allow-empty -q -m "session ended with no durable project changes"
