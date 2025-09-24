import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class BlockchainPage extends StatefulWidget {
  final ApiService api;
  const BlockchainPage({required this.api, super.key});

  @override
  State<BlockchainPage> createState() => _BlockchainPageState();
}

class _BlockchainPageState extends State<BlockchainPage> {
  List<Map<String, dynamic>> blocks = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadBlockchain();
  }

  Future<void> loadBlockchain() async {
    setState(() => isLoading = true);
    final response = await widget.api.listBlockchainEntries(); // should return Map
    setState(() {
      blocks = List<Map<String, dynamic>>.from(response['blocks'] ?? []);
      isLoading = false;
    });
  }

  Widget buildTransactionList(List<dynamic> txs) {
    if (txs.isEmpty) {
      return const Text('No transactions');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: txs.map((tx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            '• ${tx['sender']} → ${tx['receiver'] ?? tx['recipient']} | ${tx['amount']} ${tx['currency'] ?? ''} | Ref: ${tx['reference'] ?? ''}',
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
    );
  }

  Widget buildBlockCard(Map<String, dynamic> block) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Block #${block['index']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Hash: ${block['hash']}'),
            Text('Previous: ${block['previous_hash']}'),
            Text('Timestamp: ${block['timestamp']}'),
            const SizedBox(height: 8),
            const Text('Transactions:', style: TextStyle(fontWeight: FontWeight.bold)),
            buildTransactionList(block['transactions'] ?? [])
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blockchain Visualization'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : blocks.isEmpty
              ? const Center(child: Text('No blocks found'))
              : ListView.builder(
                  itemCount: blocks.length,
                  itemBuilder: (_, index) => buildBlockCard(blocks[index]),
                ),
    );
  }
}