# Smart Contracts

## Prerequisites
- Node.js LTS
- Ganache (GUI or CLI)
- Truffle: `npm i -g truffle`

## Quick start
1. Start Ganache on http://127.0.0.1:8545 with 10 unlocked accounts.
2. Install deps: `npm install`
3. Compile: `truffle compile`
4. Migrate: `truffle migrate --network development`
5. Copy build/contracts/Payments.json to backend/app/abi/Payments.json
6. Update backend/app/contract_config.json with deployed address.

## Notes
- Uses simple role management and emits events for UI.
- Currency codes stored as bytes3 (e.g., "USD", "PKR", "EUR").