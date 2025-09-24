from app.database import SessionLocal
from app.models import Transaction
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .routes.blockchain import router as blockchain_router
from .database import init_db
from .auth import router as auth_router
from .payments import router as payments_router
from .admin import router as admin_router
from .seed import seed_users
from app.core.blockchain import Blockchain
blockchain = Blockchain()

from app.core.ledger import blockchain, seed_blockchain

seed_blockchain()  # ✅ inject sample block

app = FastAPI()

# ✅ Dummy bank data for frontend dropdowns
@app.get("/banks")
def get_banks():
    return [
        {"name": "Habib Bank"},
        {"name": "Meezan Bank"},
        {"name": "Bank Alfalah"},
        {"name": "Standard Chartered"},
        {"name": "UBL"},
    ]

from fastapi import APIRouter

router = APIRouter()

@router.get("/blockchain")
def get_blockchain():
    return { "blocks": blockchain.chain }

from fastapi import APIRouter
from app.database import SessionLocal
from app.models import Transaction
from datetime import datetime
import json, hashlib

router = APIRouter()

@router.post("/payments/receive")
def receive_payment(tx_id: int):
    session = SessionLocal()
    tx = session.query(Transaction).filter_by(id=tx_id).first()

    if tx and tx.status == "AUTHORIZED":
        tx.status = "RECEIVED"
        session.commit()

        # Add to blockchain
        block_data = {
            "id": tx.id,
            "sender": tx.sender,
            "receiver": tx.receiver,
            "amount": tx.amount,
            "currency": tx.currency,
            "reference": tx.reference,
            "status": tx.status,
            "timestamp": datetime.utcnow().isoformat()
        }

        blockchain.add_block([block_data])
        return {"success": True}

    return {"success": False}

# ✅ CORS setup
origins = [
    "http://localhost:60364",
    "http://127.0.0.1:60364",
    "http://192.168.2.112:60364",
    "*"
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ✅ Initialize DB and seed users
init_db()
seed_users()

# ✅ Include routers
app.include_router(auth_router)
app.include_router(payments_router)
app.include_router(admin_router)
app.include_router(blockchain_router)  # ✅ Register blockchain routes
@app.get("/blockchain")
def get_blockchain():
    return { "blocks": blockchain.chain }