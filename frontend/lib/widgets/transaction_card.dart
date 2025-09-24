import 'package:flutter/material.dart';
import 'package:blockchain_poc/models/payment_tx.dart';

class TransactionCard extends StatelessWidget {
  final PaymentTx tx;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const TransactionCard({
    super.key,
    required this.tx,
    this.onApprove,
    this.onReject,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case "pending":
      case "pending_auth":
        return Colors.orange;
      case "authorized":
        return Colors.green;
      case "rejected":
        return Colors.red;
      case "received":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${tx.sender} → ${tx.receiver}",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(tx.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tx.status.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text("${tx.amount} ${tx.currency}", style: const TextStyle(fontSize: 14)),
            if (tx.reference.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text("Ref: ${tx.reference}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ),
            if (onApprove != null || onReject != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onApprove != null)
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        tooltip: "Approve",
                        onPressed: onApprove,
                      ),
                    if (onReject != null)
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        tooltip: "Reject",
                        onPressed: onReject,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}