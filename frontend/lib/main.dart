import 'package:blockchain_poc/pages/blockchain_page.dart';
import 'package:flutter/material.dart';
import 'package:blockchain_poc/services/api_service.dart';
import 'package:blockchain_poc/pages/sender_page.dart';
import 'package:blockchain_poc/pages/receiver_page.dart';
import 'package:blockchain_poc/pages/authorizer_page.dart';
import 'package:blockchain_poc/pages/admin_page.dart';
import 'package:blockchain_poc/pages/bank_page.dart';
import 'package:google_fonts/google_fonts.dart'; // ✅ Add this

void main() {
  runApp(const BlockchainApp());
}

class BlockchainApp extends StatelessWidget {
  const BlockchainApp({super.key});
  static final api = ApiService('http://127.0.0.1:8000');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blockchain POC',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        textTheme: GoogleFonts.poppinsTextTheme(), // ✅ Modern font
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          foregroundColor: Colors.white,
          elevation: 2,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
          labelStyle: TextStyle(color: Color(0xFF1A237E)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1A237E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        cardTheme: const CardThemeData(
  elevation: 3,
  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  color: Colors.white,
),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(api: api),
        '/sender': (context) => SenderPage(api: api),
        '/receiver': (context) => ReceiverPage(api: api),
        '/authorizer': (context) => AuthorizerPage(api: api),
        '/admin': (context) => AdminPage(api: api),
        '/bank': (context) => BankPage(api: api),
        '/blockchain': (context) => BlockchainPage(api: api),
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  final ApiService api;
  const LoginPage({required this.api, super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    setState(() => isLoading = true);
    final role = await widget.api.login(
      username: usernameController.text.trim(),
      password: passwordController.text.trim(),
    );
    setState(() => isLoading = false);

    final routes = {
      'sender': '/sender',
      'receiver': '/receiver',
      'authorizer': '/authorizer',
      'admin': '/admin',
      'bank': '/bank',
    };

    if (role != null && routes.containsKey(role)) {
      Navigator.pushReplacementNamed(context, routes[role]!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid credentials or unsupported role')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Welcome Back', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
              onPressed: isLoading ? null : login,
              child: isLoading ? const CircularProgressIndicator() : const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

