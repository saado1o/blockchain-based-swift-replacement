class PaymentTx {
  final int id;
  final String sender;
  final String receiver;
  final String senderBankId;
  final String receiverBankId;
  final String senderAccount;
  final String receiverAccount;
  final double amount;
  final String currency;
  final String reference;
  final String status;

  PaymentTx({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.senderBankId,
    required this.receiverBankId,
    required this.senderAccount,
    required this.receiverAccount,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.status,
  });

  factory PaymentTx.fromJson(Map<String, dynamic> json) {
    return PaymentTx(
      id: int.tryParse(json['id'].toString()) ?? 0,
      sender: json['sender'],
      receiver: json['receiver'],
      senderBankId: json['sender_bank_id'],
      receiverBankId: json['receiver_bank_id'],
      senderAccount: json['sender_account'],
      receiverAccount: json['receiver_account'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      currency: json['currency'],
      reference: json['reference'] ?? '',
      status: json['status']?.toString().toLowerCase() ?? 'unknown',
    );
  }
}