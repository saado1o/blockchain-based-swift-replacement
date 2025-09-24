import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';

class SenderPage extends StatefulWidget {
  final ApiService api;
  const SenderPage({required this.api, super.key});

  @override
  State<SenderPage> createState() => _SenderPageState();
}

class _SenderPageState extends State<SenderPage> {
  final amountController = TextEditingController();
  final referenceController = TextEditingController();
  final senderBankIdController = TextEditingController();
  final receiverBankIdController = TextEditingController();
  final senderAccountController = TextEditingController();
  final receiverAccountController = TextEditingController();

  String selectedReceiver = '';
  String selectedCurrency = 'USD';
  List<String> bankNames = [];
  double balance = 0;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadBanks();
    loadBalance();
  }

  Future<void> loadBanks() async {
    final banks = await widget.api.listBanks();
    setState(() {
      bankNames = banks.map((b) => b['name'].toString()).toList();
      if (bankNames.isNotEmpty) selectedReceiver = bankNames.first;
    });
  }

  Future<void> loadBalance() async {
    final b = await widget.api.getBalance(username: 'sender1', role: 'sender');
    setState(() => balance = b);
  }

  Future<void> submitPayment() async {
    final amount = double.tryParse(amountController.text.trim()) ?? 0;
    final reference = referenceController.text.trim();
    final senderBankId = senderBankIdController.text.trim();
    final receiverBankId = receiverBankIdController.text.trim();
    final senderAccount = senderAccountController.text.trim();
    final receiverAccount = receiverAccountController.text.trim();

    if (amount <= 0 ||
        selectedReceiver.isEmpty ||
        senderBankId.isEmpty ||
        receiverBankId.isEmpty ||
        senderAccount.isEmpty ||
        receiverAccount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    final success = await widget.api.createPayment(
      sender: 'sender1',
      receiver: selectedReceiver,
      amount: amount,
      currency: selectedCurrency,
      reference: reference,
      senderBankId: senderBankId,
      receiverBankId: receiverBankId,
      senderAccount: senderAccount,
      receiverAccount: receiverAccount,
    );

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Payment created' : 'Failed to create payment')),
    );

    if (success) loadBalance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sender Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: bankNames.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Balance: \$${balance.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Text('Create Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    DropdownButton<String>(
                      value: selectedReceiver,
                      onChanged: (value) => setState(() => selectedReceiver = value ?? ''),
                      items: bankNames.map((name) {
                        return DropdownMenuItem<String>(
                          value: name,
                          child: Text(name),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
                    const SizedBox(height: 16),
                    TextField(controller: referenceController, decoration: const InputDecoration(labelText: 'Reference')),
                    const SizedBox(height: 16),
                    TextField(controller: senderBankIdController, decoration: const InputDecoration(labelText: 'Sender Bank ID')),
                    const SizedBox(height: 16),
                    TextField(controller: receiverBankIdController, decoration: const InputDecoration(labelText: 'Receiver Bank ID')),
                    const SizedBox(height: 16),
                    TextField(controller: senderAccountController, decoration: const InputDecoration(labelText: 'Sender Account')),
                    const SizedBox(height: 16),
                    TextField(controller: receiverAccountController, decoration: const InputDecoration(labelText: 'Receiver Account')),
                    const SizedBox(height: 16),
                    DropdownButton<String>(
                      value: selectedCurrency,
                      onChanged: (value) => setState(() => selectedCurrency = value ?? 'USD'),
                      items: const [
                        DropdownMenuItem(value: 'USD', child: Text('USD')),
                        DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                        DropdownMenuItem(value: 'PKR', child: Text('PKR')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: isLoading ? null : submitPayment,
                      child: isLoading ? const CircularProgressIndicator() : const Text('Send Payment'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}