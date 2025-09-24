from datetime import datetime
import json
import hashlib
from fastapi import APIRouter
from app.core.blockchain import Blockchain  # adjust path if needed

router = APIRouter()
blockchain = Blockchain()  # instantiate your blockchain

from app.core.ledger import blockchain

@router.get("/blockchain")
def get_blockchain():
    return { "blocks": blockchain.chain }

@router.get("/blockchain/latest")
def get_latest_block():
    return blockchain.chain[-1] if blockchain.chain else {}

class Blockchain:
    def __init__(self):
        self.chain = []
        self.create_genesis_block()

    def create_genesis_block(self):
        self.chain.append({
            "index": 1,
            "hash": "000000",
            "previous_hash": "000000",
            "timestamp": "2025-09-23T22:00:00",
            "transactions": []
        })

    def add_block(self, transactions):
        previous = self.chain[-1]
        new_block = {
            "index": len(self.chain) + 1,
            "previous_hash": previous["hash"],
            "timestamp": datetime.utcnow().isoformat(),
            "transactions": transactions,
            "hash": self.generate_hash(transactions, previous["hash"])
        }
        self.chain.append(new_block)

    def generate_hash(self, transactions, previous_hash):
        # Simplified hash logic
        raw = json.dumps(transactions) + previous_hash
        return hashlib.sha256(raw.encode()).hexdigest()