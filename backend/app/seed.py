from .database import SessionLocal
from .models import User

def seed_users():
    session = SessionLocal()
    demo_users = [
        {"username": "sender1", "password": "pass", "role": "sender"},
        {"username": "receiver1", "password": "pass", "role": "receiver"},
        {"username": "auth1", "password": "pass", "role": "authorizer"},
        {"username": "bank1", "password": "pass", "role": "bank"},
        {"username": "admin", "password": "admin", "role": "admin"},
    ]
    for u in demo_users:
        exists = session.query(User).filter_by(username=u["username"]).first()
        if not exists:
            session.add(User(**u))
    session.commit()
    print("✅ Demo users seeded.")