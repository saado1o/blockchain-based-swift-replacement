import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  ApiService(this.baseUrl);

  Future<String?> login({required String username, required String password}) async {
    final body = jsonEncode({'username': username, 'password': password});
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print('Login response: ${response.statusCode} → ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['role'];
      }
    } catch (e) {
      print('Login error: $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> listBanks() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/payments/banks'));
      print('Banks response: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Banks error: $e');
    }
    return [];
  }

  Future<bool> createPayment({
    required String sender,
    required String receiver,
    required double amount,
    required String currency,
    required String reference,
    required String senderBankId,
    required String receiverBankId,
    required String senderAccount,
    required String receiverAccount,
  }) async {
    final body = jsonEncode({
      'sender': sender,
      'receiver': receiver,
      'amount': amount,
      'currency': currency,
      'reference': reference,
      'sender_bank_id': senderBankId,
      'receiver_bank_id': receiverBankId,
      'sender_account': senderAccount,
      'receiver_account': receiverAccount,
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/create'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print('Create payment response: ${response.body}');
      return response.statusCode == 200;
    } catch (e) {
      print('Create payment error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> listRawTransactions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/payments/list'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['transactions']);
      }
    } catch (e) {
      print('Transaction list error: $e');
    }
    return [];
  }


  Future<bool> authorizePayment({required int txId, required bool approved}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payments/authorize?tx_id=$txId&approved=$approved')
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Authorize error: $e');
      return false;
    }
  }

  Future<double> getBalance({required String username, required String role}) async {
    final txs = await listRawTransactions();
    double balance = 0;

    for (final tx in txs) {
      if (role == 'sender' && tx['sender'] == username && tx['status'] != 'REJECTED') {
        balance -= (tx['amount'] as num).toDouble();
      } else if (role == 'receiver' && tx['receiver'] == username && tx['status'] == 'RECEIVED') {
        balance += (tx['amount'] as num).toDouble();
      }
    }

    return balance;
  }

  Future<bool> receivePayment({required int txId}) async {
    final response = await http.post(Uri.parse('$baseUrl/payments/receive?tx_id=$txId'));
    return response.statusCode == 200;
  }

  Future<Map<String, dynamic>> listBlockchainEntries() async {
  final response = await http.get(Uri.parse('$baseUrl/blockchain'));
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    return { "blocks": [] };
  }
}
}