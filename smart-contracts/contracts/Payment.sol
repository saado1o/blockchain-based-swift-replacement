// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

/**
 * @title Cross-border Payments PoC
 * - Roles: admin, sender, receiver, authorizer, bank
 * - Flow: sender creates -> authorizer approves/rejects -> receiver marks received
 * - Multi-currency: bytes3 code ("USD","PKR","EUR")
 */
contract Payments {
    enum Status { PENDING_AUTH, AUTHORIZED, REJECTED, RECEIVED }

    struct Tx {
        uint256 id;
        address sender;
        address receiver;
        address authorizer;
        address senderBank;
        address receiverBank;
        uint256 amount;
        bytes3 currency;
        Status status;
        string reference;
        uint256 createdAt;
        uint256 receivedAt;
        address authorizedBy;
    }

    address public admin;

    mapping(address => bool) public isSender;
    mapping(address => bool) public isReceiver;
    mapping(address => bool) public isAuthorizer;
    mapping(address => bool) public isBank;

    uint256 public nextId;
    mapping(uint256 => Tx) public transactions;
    uint256[] public allTxIds;

    event PaymentCreated(uint256 indexed id, address indexed sender, address indexed receiver, uint256 amount, bytes3 currency);
    event PaymentAuthorized(uint256 indexed id, address indexed authorizer);
    event PaymentRejected(uint256 indexed id, address indexed authorizer);
    event PaymentReceived(uint256 indexed id, address indexed receiver, uint256 amount, bytes3 currency);

    modifier onlyAdmin() {
        require(msg.sender == admin, "admin only");
        _;
    }

    constructor() {
        admin = msg.sender;
        nextId = 1;
    }

    // Role management (admin)
    function setSender(address user, bool value) external onlyAdmin { isSender[user] = value; }
    function setReceiver(address user, bool value) external onlyAdmin { isReceiver[user] = value; }
    function setAuthorizer(address user, bool value) external onlyAdmin { isAuthorizer[user] = value; }
    function setBank(address user, bool value) external onlyAdmin { isBank[user] = value; }

    // Create payment (sender)
    function createPayment(
        address receiver,
        address authorizer,
        address senderBank,
        address receiverBank,
        uint256 amount,
        bytes3 currency,
        string memory reference
    ) external returns (uint256 id) {
        require(isSender[msg.sender], "sender only");
        require(isReceiver[receiver], "invalid receiver");
        require(isAuthorizer[authorizer], "invalid authorizer");
        require(isBank[senderBank] && isBank[receiverBank], "invalid bank");
        require(amount > 0, "amount>0");

        id = nextId++;
        Tx storage t = transactions[id];
        t.id = id;
        t.sender = msg.sender;
        t.receiver = receiver;
        t.authorizer = authorizer;
        t.senderBank = senderBank;
        t.receiverBank = receiverBank;
        t.amount = amount;
        t.currency = currency;
        t.status = Status.PENDING_AUTH;
        t.reference = reference;
        t.createdAt = block.timestamp;

        allTxIds.push(id);
        emit PaymentCreated(id, msg.sender, receiver, amount, currency);
    }

    // Authorize/Reject (authorizer)
    function authorizePayment(uint256 id, bool approved) external {
        require(isAuthorizer[msg.sender], "authorizer only");
        Tx storage t = transactions[id];
        require(t.id == id, "not found");
        require(t.status == Status.PENDING_AUTH, "not pending");

        t.authorizedBy = msg.sender;
        if (approved) {
            t.status = Status.AUTHORIZED;
            emit PaymentAuthorized(id, msg.sender);
        } else {
            t.status = Status.REJECTED;
            emit PaymentRejected(id, msg.sender);
        }
    }

    // Receive (receiver)
    function markReceived(uint256 id) external {
        Tx storage t = transactions[id];
        require(t.id == id, "not found");
        require(t.status == Status.AUTHORIZED, "not authorized");
        require(msg.sender == t.receiver, "receiver only");

        t.status = Status.RECEIVED;
        t.receivedAt = block.timestamp;
        emit PaymentReceived(id, msg.sender, t.amount, t.currency);
    }

    // Helpers
    function getTx(uint256 id) external view returns (Tx memory) {
        return transactions[id];
    }

    function listTxIds() external view returns (uint256[] memory) {
        return allTxIds;
    }
}