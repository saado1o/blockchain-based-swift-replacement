# Backend (FastAPI)

## Quick start
1. python -m venv .venv && source .venv/bin/activate  # Windows: .venv\Scripts\activate
2. pip install -r requirements.txt
3. uvicorn app.main:app --reload

## Overview
- Auth: simple token-based (demo only)
- Roles: sender, receiver, authorizer, bank, admin
- Multi-currency transactions recorded in a toy blockchain
- Endpoints under /auth, /payments, /banks, /blockchain, /admin

## Notes
This is a PoC with in-memory storage. Restarting the server resets state.