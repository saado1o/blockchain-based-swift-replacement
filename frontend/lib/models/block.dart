import 'package:blockchain_poc/models/payment_tx.dart';

class Block {
  final int index;
  final String prevHash;
  final String hash;
  final List<PaymentTx> transactions;

  Block({
    required this.index,
    required this.prevHash,
    required this.hash,
    required this.transactions,
  });

  factory Block.fromJson(Map<String, dynamic> json) {
    return Block(
      index: int.tryParse(json['index'].toString()) ?? 0,
      prevHash: json['prevHash'] ?? '',
      hash: json['hash'] ?? '',
      transactions: (json['transactions'] as List<dynamic>)
          .map((tx) => PaymentTx.fromJson(tx))
          .toList(),
    );
  }
}