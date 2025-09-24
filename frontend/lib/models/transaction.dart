class PaymentTx {
  final String id;
  final String status;
  final String senderBankId;
  final String receiverBankId;
  final String senderAccount;
  final String receiverAccount;
  final double amount;
  final String currency;
  final String? reference;

  PaymentTx({
    required this.id,
    required this.status,
    required this.senderBankId,
    required this.receiverBankId,
    required this.senderAccount,
    required this.receiverAccount,
    required this.amount,
    required this.currency,
    this.reference,
  });

  factory PaymentTx.fromJson(Map<String, dynamic> j) {
    return PaymentTx(
      id: j["id"],
      status: j["status"],
      senderBankId: j["sender_bank_id"],
      receiverBankId: j["receiver_bank_id"],
      senderAccount: j["sender_account"],
      receiverAccount: j["receiver_account"],
      amount: (j["amount"] as num).toDouble(),
      currency: j["currency"],
      reference: j["reference"],
    );
  }
}