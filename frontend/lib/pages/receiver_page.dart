import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class ReceiverPage extends StatefulWidget {
  final ApiService api;
  const ReceiverPage({required this.api, super.key});

  @override
  State<ReceiverPage> createState() => _ReceiverPageState();
}

class _ReceiverPageState extends State<ReceiverPage> {
  List<Map<String, dynamic>> receivedTransactions = [];
  List<Map<String, dynamic>> authorizedTransactions = [];
  double balance = 0;
  bool isLoading = false;

  final receiverName = 'Habib Bank';

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    setState(() => isLoading = true);
    final txs = await widget.api.listRawTransactions();
    final b = await widget.api.getBalance(username: receiverName, role: 'receiver');
    setState(() {
      balance = b;
      receivedTransactions = txs.where((tx) =>
        tx['receiver']?.toLowerCase() == receiverName.toLowerCase() &&
        tx['status'] == 'RECEIVED'
      ).toList();
      authorizedTransactions = txs.where((tx) =>
        tx['receiver']?.toLowerCase() == receiverName.toLowerCase() &&
        (tx['status'] == 'AUTHORIZED' || tx['status'] == 'PENDING_AUTH')
      ).toList();
      isLoading = false;
    });
  }

  Future<void> receivePayment(int txId) async {
    final success = await widget.api.receivePayment(txId: txId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment received')),
      );
      await loadAll();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to receive payment')),
      );
    }
  }

  Widget buildTransactionList(String title, List<Map<String, dynamic>> txs, {bool showReceive = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        if (txs.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('No transactions found'),
          )
        else
          ...txs.map((tx) => Card(
                child: ListTile(
                  title: Text('${tx['sender']} → ${tx['receiver']}'),
                  subtitle: Text('${tx['amount']} ${tx['currency']} • Ref: ${tx['reference'] ?? ''}'),
                  trailing: showReceive
                      ? ElevatedButton(
                          onPressed: () => receivePayment(tx['id']),
                          child: const Text('Receive'),
                        )
                      : Text(tx['status'], style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receiver Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Balance: \$${balance.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  buildTransactionList('Authorized Payments', authorizedTransactions, showReceive: true),
                  buildTransactionList('Received Payments', receivedTransactions),
                ],
              ),
            ),
    );
  }
}