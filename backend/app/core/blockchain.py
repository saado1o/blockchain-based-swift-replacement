import hashlib, json
from datetime import datetime

class Blockchain:
    def __init__(self):
        self.chain = []
        self.create_genesis_block()

    def create_genesis_block(self):
        self.chain.append({
            "index": 1,
            "hash": "000000",
            "previous_hash": "0",
            "timestamp": datetime.utcnow().isoformat(),
            "transactions": []
        })

    def add_block(self, transactions):
        previous = self.chain[-1]
        block = {
            "index": len(self.chain) + 1,
            "previous_hash": previous["hash"],
            "timestamp": datetime.utcnow().isoformat(),
            "transactions": transactions
        }
        block["hash"] = self.generate_hash(block)
        self.chain.append(block)

    def generate_hash(self, block):
        block_string = json.dumps(block, sort_keys=True).encode()
        return hashlib.sha256(block_string).hexdigest()