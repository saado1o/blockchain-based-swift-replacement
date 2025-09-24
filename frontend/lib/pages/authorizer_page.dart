import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class AuthorizerPage extends StatefulWidget {
  final ApiService api;
  const AuthorizerPage({required this.api, super.key});

  @override
  State<AuthorizerPage> createState() => _AuthorizerPageState();
}

class _AuthorizerPageState extends State<AuthorizerPage> {
  List<Map<String, dynamic>> pending = [];
  List<Map<String, dynamic>> approved = [];
  List<Map<String, dynamic>> rejected = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    setState(() => isLoading = true);
    final txs = await widget.api.listRawTransactions();
    setState(() {
      pending = txs.where((tx) =>
        tx['status'] == 'PENDING' || tx['status'] == 'PENDING_AUTH'
      ).toList();
      approved = txs.where((tx) => tx['status'] == 'AUTHORIZED').toList();
      rejected = txs.where((tx) => tx['status'] == 'REJECTED').toList();
      isLoading = false;
    });
  }

  Future<void> handleAuthorization(int txId, bool approvedStatus) async {
    final success = await widget.api.authorizePayment(txId: txId, approved: approvedStatus);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(approvedStatus ? 'Transaction approved' : 'Transaction rejected')),
      );
      await loadTransactions();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update transaction')),
      );
    }
  }

  Widget buildTransactionList(String title, List<Map<String, dynamic>> txs, {bool showActions = false}) {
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
                  trailing: showActions
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check, color: Colors.green),
                              onPressed: () => handleAuthorization(tx['id'], true),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () => handleAuthorization(tx['id'], false),
                            ),
                          ],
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
        title: const Text('Authorizer Dashboard'),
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
                  buildTransactionList('Pending Transactions', pending, showActions: true),
                  buildTransactionList('Approved Transactions', approved),
                  buildTransactionList('Rejected Transactions', rejected),
                ],
              ),
            ),
    );
  }
}