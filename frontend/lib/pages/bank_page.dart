import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class BankPage extends StatefulWidget {
  final ApiService api;
  const BankPage({required this.api, super.key});

  @override
  State<BankPage> createState() => _BankPageState();
}

class _BankPageState extends State<BankPage> {
  List<Map<String, dynamic>> blocks = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadBlockchain();
  }

  Future<void> loadBlockchain() async {
    setState(() => isLoading = true);
    final response = await widget.api.listBlockchainEntries(); // returns Map
    setState(() {
      blocks = List<Map<String, dynamic>>.from(response['blocks'] ?? []); // ✅ extract 'blocks' list
      isLoading = false;
    });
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
            Text('Tx Count: ${block['transactions']?.length ?? 0}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Dashboard'),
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
              ? const Center(child: Text('No blockchain entries found'))
              : ListView.builder(
                  itemCount: blocks.length,
                  itemBuilder: (_, index) => buildBlockCard(blocks[index]),
                ),
    );
  }
}