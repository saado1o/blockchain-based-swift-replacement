import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class AdminPage extends StatefulWidget {
  final ApiService api;
  const AdminPage({required this.api, super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> transactions = [];

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final txs = await widget.api.listRawTransactions();
    setState(() => transactions = txs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.link),
              label: const Text('View Blockchain'),
              onPressed: () => Navigator.pushNamed(context, '/blockchain'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: transactions.isEmpty
                  ? const Center(child: Text('No transactions found'))
                  : ListView.builder(
                      itemCount: transactions.length,
                      itemBuilder: (_, index) {
                        final tx = transactions[index];
                        return Card(
                          child: ListTile(
                            title: Text('${tx['sender']} → ${tx['receiver']}'),
                            subtitle: Text('${tx['amount']} ${tx['currency']} • ${tx['status']}'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}