from app.core.blockchain import Blockchain

blockchain = Blockchain()
from datetime import datetime

def seed_blockchain():
    sample_transactions = [
        {
            "id": 101,
            "sender": "sender1",
            "receiver": "Habib Bank",
            "amount": 250.0,
            "currency": "USD",
            "reference": "INV-001",
            "status": "RECEIVED",
            "timestamp": datetime.utcnow().isoformat()
        },
        {
            "id": 102,
            "sender": "sender1",
            "receiver": "Habib Bank",
            "amount": 500.0,
            "currency": "USD",
            "reference": "Salary Sept",
            "status": "RECEIVED",
            "timestamp": datetime.utcnow().isoformat()
        }
    ]

    blockchain.add_block(sample_transactions)