from fastapi import APIRouter, HTTPException
from ..auth import authenticate
from ..database import DB
from ..models import LoginRequest

router = APIRouter()
db: DB = None  # injected in main.py

@router.post("/login")
def login(req: LoginRequest):
    result = authenticate(db, req.username, req.password)
    if not result:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return result