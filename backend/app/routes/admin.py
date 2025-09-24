from fastapi import APIRouter, Header, HTTPException
from typing import Optional
from ..auth import require_role
from ..database import DB
from .blockchain import Blockchain

router = APIRouter()
db: DB = None         # injected in main.py
chain: Blockchain = None

def get_token(authorization: Optional[str]) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing token")
    return authorization.split(" ", 1)[1]

@router.get("/users")
def list_users(authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    require_role(db, token, allowed=["admin"])
    return {"users": db.users}

@router.post("/reset")
def reset_demo(authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    require_role(db, token, allowed=["admin"])
    db.sessions.clear()
    db.transactions.clear()
    db.pending.clear()
    chain.__init__()  # recreate chain
    return {"message": "Demo reset"}