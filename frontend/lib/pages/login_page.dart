import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';
import 'package:blockchain_poc/pages/sender_page.dart';
import 'package:blockchain_poc/pages/receiver_page.dart';
import 'package:blockchain_poc/pages/authorizer_page.dart';
import 'package:blockchain_poc/pages/admin_page.dart';
import 'package:blockchain_poc/pages/bank_page.dart';

class LoginPage extends StatefulWidget {
  final ApiService api;
  const LoginPage({required this.api, super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> handleLogin() async {
    setState(() => isLoading = true);

    final role = await widget.api.login(
      username: usernameController.text.trim(),
      password: passwordController.text.trim(),
    );

    setState(() => isLoading = false);

    if (role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid credentials')),
      );
      return;
    }

    Widget nextPage;
    switch (role) {
      case 'Sender':
        nextPage = SenderPage(api: widget.api);
        break;
      case 'Receiver':
        nextPage = ReceiverPage(api: widget.api);
        break;
      case 'Authorizer':
        nextPage = AuthorizerPage(api: widget.api);
        break;
      case 'Admin':
        nextPage = AdminPage(api: widget.api);
        break;
      case 'Bank':
        nextPage = BankPage(api: widget.api);
        break;
      default:
        nextPage = SenderPage(api: widget.api);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Welcome to Blockchain Swift Replacement',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isLoading ? null : handleLogin,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}