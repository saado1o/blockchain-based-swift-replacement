from fastapi import APIRouter, Header, HTTPException
from typing import Optional
from ..auth import require_role
from ..database import DB
from ..models import CreatePaymentRequest, AuthorizeRequest, ReceiveRequest
from ..utils import new_tx_id, now
from .blockchain import Blockchain

router = APIRouter()
db: DB = None       # injected in main.py
chain: Blockchain = None

def get_token(authorization: Optional[str]) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing token")
    return authorization.split(" ", 1)[1]

from app.core.ledger import blockchain  # ✅ shared instance
from app.database import SessionLocal
from app.models import Transaction
from datetime import datetime

@router.post("/payments/receive")
def receive_payment(tx_id: int):
    session = SessionLocal()
    tx = session.query(Transaction).filter_by(id=tx_id).first()

    if tx and tx.status == "AUTHORIZED":
        tx.status = "RECEIVED"
        session.commit()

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

        blockchain.add_block([block_data])  # ✅ this adds a new block
        return {"success": True}

    return {"success": False}

@router.post("/create")
def create_payment(req: CreatePaymentRequest, authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    session = require_role(db, token, allowed=["sender"])
    tx = {
        "id": new_tx_id(),
        "status": "PENDING_AUTH",
        "created_at": now(),
        "sender_username": session["username"],
        "sender_bank_id": req.sender_bank_id,
        "receiver_bank_id": req.receiver_bank_id,
        "sender_account": req.sender_account,
        "receiver_account": req.receiver_account,
        "amount": req.amount,
        "currency": req.currency,
        "reference": req.reference,
        "authorized_by": None,
        "received_at": None,
    }
    db.add_pending(tx)
    return {"message": "Payment created and pending authorization", "tx": tx}

@router.post("/authorize")
def authorize_payment(req: AuthorizeRequest, authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    session = require_role(db, token, allowed=["authorizer"])
    tx = db.pending.get(req.tx_id)
    if not tx:
        raise HTTPException(status_code=404, detail="Transaction not found or already processed")

    if not req.approved:
        tx["status"] = "REJECTED"
        db.remove_pending(req.tx_id)
        db.add_transaction(tx)
        chain.add_block([{"event": "REJECTED", "tx_id": tx["id"], "actor": session["username"]}])
        return {"message": "Payment rejected", "tx": tx}

    tx["status"] = "AUTHORIZED"
    tx["authorized_by"] = session["username"]
    # Move from pending to transactions, but still awaiting receiver confirmation
    db.remove_pending(req.tx_id)
    db.add_transaction(tx)
    chain.add_block([{"event": "AUTHORIZED", "tx_id": tx["id"], "actor": session["username"]}])
    return {"message": "Payment authorized", "tx": tx}

@router.post("/receive")
def receive_payment(req: ReceiveRequest, authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    session = require_role(db, token, allowed=["receiver"])
    tx = db.transactions.get(req.tx_id)
    if not tx:
        raise HTTPException(status_code=404, detail="Transaction not found")
    if tx["status"] != "AUTHORIZED":
        raise HTTPException(status_code=400, detail="Transaction not authorized")

    tx["status"] = "RECEIVED"
    tx["received_at"] = now()
    chain.add_block([{
        "event": "RECEIVED",
        "tx_id": tx["id"],
        "actor": session["username"],
        "amount": tx["amount"],
        "currency": tx["currency"]
    }])
    return {"message": "Payment received", "tx": tx}

from app.core.ledger import blockchain
from app.database import SessionLocal
from app.models import Transaction
from datetime import datetime

@router.post("/payments/receive")
def receive_payment(tx_id: int):
    session = SessionLocal()
    tx = session.query(Transaction).filter_by(id=tx_id).first()

    if tx and tx.status == "AUTHORIZED":
        tx.status = "RECEIVED"
        session.commit()

        # ✅ Add transaction to blockchain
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


@router.get("/list")
def list_transactions(authorization: Optional[str] = Header(None)):
    token = get_token(authorization)
    require_role(db, token, allowed=["sender", "receiver", "authorizer", "bank", "admin"])
    return {"transactions": list(db.transactions.values()), "pending": list(db.pending.values())}