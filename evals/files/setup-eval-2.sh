#!/bin/bash
# Sets up a Python project simulating a session where:
# - A new public API endpoint was added (README needs updating)
# - The agent used the wrong naming convention and was corrected by the user
set -e

PROJECT_DIR="${1:-/tmp/eval-session-2}"
rm -rf "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/src"
cd "$PROJECT_DIR"

git init -q
git config user.email "test@test.com"
git config user.name "Test"

cat > AGENTS.md << 'EOF'
# Agent Instructions

## Stack
Python 3.11, FastAPI, SQLAlchemy.

## Conventions
- Use snake_case for all Python identifiers.
- Run `make test` before committing.

## API
Base URL: /api/v1
EOF

cat > README.md << 'EOF'
# payments-service

Internal payments microservice.

## API Endpoints

### POST /api/v1/payments
Create a new payment.

### GET /api/v1/payments/{id}
Retrieve a payment by ID.
EOF

cat > Makefile << 'EOF'
test:
	pytest tests/

lint:
	ruff check src/
EOF

git add .
git commit -q -m "initial project setup"

# Simulate this session's work: add a new endpoint
cat > src/refunds.py << 'EOF'
from fastapi import APIRouter

router = APIRouter()

@router.post("/api/v1/refunds")
async def create_refund(payment_id: str, amount: float):
    """Issue a refund for a payment."""
    return {"status": "refunded", "payment_id": payment_id, "amount": amount}

@router.get("/api/v1/refunds/{refund_id}")
async def get_refund(refund_id: str):
    """Retrieve a refund by ID."""
    return {"refund_id": refund_id}
EOF

git add .
git commit -q -m "add refunds endpoint"

echo "Project set up at $PROJECT_DIR"
