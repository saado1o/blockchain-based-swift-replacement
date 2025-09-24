from fastapi import APIRouter
from .database import SessionLocal
from .models import User, Transaction

router = APIRouter()

@router.post("/admin/reset")
def reset_demo():
    session = SessionLocal()
    session.query(Transaction).delete()
    session.query(User).delete()
    demo_users = [
        {"username": "sender1", "password": "pass", "role": "sender"},
        {"username": "receiver1", "password": "pass", "role": "receiver"},
        {"username": "auth1", "password": "pass", "role": "authorizer"},
        {"username": "bank1", "password": "pass", "role": "bank"},
        {"username": "admin", "password": "admin", "role": "admin"},
    ]
    for u in demo_users:
        session.add(User(**u))
    session.commit()
    return {"status": "reset complete"}

@router.get("/admin/users")
def list_users():
    session = SessionLocal()
    users = session.query(User).all()
    return {"users": [u.__dict__ for u in users]}