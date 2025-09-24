from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from .database import SessionLocal
from .models import Transaction

router = APIRouter()

class PaymentRequest(BaseModel):
    sender: str
    receiver: str
    sender_bank_id: str
    receiver_bank_id: str
    sender_account: str
    receiver_account: str
    amount: float
    currency: str
    reference: str = ""

@router.post("/payments/create")
def create_payment(req: PaymentRequest):
    session = SessionLocal()
    tx = Transaction(**req.dict())
    tx.status = "PENDING_AUTH"  # ✅ Explicitly set status
    session.add(tx)
    session.commit()
    return {"tx_id": tx.id, "status": tx.status}

@router.post("/payments/authorize")
def authorize(tx_id: int, approved: bool):
    session = SessionLocal()
    tx = session.query(Transaction).filter_by(id=tx_id).first()
    if not tx:
        raise HTTPException(status_code=404, detail="Transaction not found")
    tx.status = "AUTHORIZED" if approved else "REJECTED"
    session.commit()
    return {"tx_id": tx.id, "status": tx.status}

@router.post("/payments/receive")
def receive(tx_id: int):
    session = SessionLocal()
    tx = session.query(Transaction).filter_by(id=tx_id).first()
    if not tx or tx.status != "AUTHORIZED":
        raise HTTPException(status_code=400, detail="Invalid transaction state")
    tx.status = "RECEIVED"
    session.commit()
    return {"tx_id": tx.id, "status": tx.status}

@router.get("/payments/list")
def list_payments():
    session = SessionLocal()
    txs = session.query(Transaction).all()
    return {
        "transactions": [
            {
                "id": t.id,
                "sender": t.sender,
                "receiver": t.receiver,
                "amount": t.amount,
                "currency": t.currency,
                "status": t.status,
                "reference": t.reference,
                "sender_bank_id": t.sender_bank_id,
                "receiver_bank_id": t.receiver_bank_id,
                "sender_account": t.sender_account,
                "receiver_account": t.receiver_account,
            }
            for t in txs
        ]
    }

# ✅ NEW: Bank list endpoint for frontend dropdowns
@router.get("/payments/banks")
def list_banks():
    return [
        {"name": "Habib Bank"},
        {"name": "Meezan Bank"},
        {"name": "Bank Alfalah"},
        {"name": "Standard Chartered"},
        {"name": "UBL"},
    ]