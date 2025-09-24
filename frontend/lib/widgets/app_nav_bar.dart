import 'package:flutter/material.dart';
import 'package:blockchain_poc/pages/sender_page.dart';
import 'package:blockchain_poc/pages/receiver_page.dart';
import 'package:blockchain_poc/pages/authorizer_page.dart';
import 'package:blockchain_poc/pages/admin_page.dart';
import 'package:blockchain_poc/pages/bank_page.dart';
import 'package:blockchain_poc/pages/blockchain_page.dart';
import 'package:blockchain_poc/services/api_service.dart';

class AppNavBar extends StatelessWidget {
  final ApiService api;
  final int currentIndex;

  const AppNavBar({super.key, required this.api, required this.currentIndex});

  void _navigate(BuildContext context, int index) {
    final pages = [
      SenderPage(api: api),
      ReceiverPage(api: api),
      AuthorizerPage(api: api),
      AdminPage(api: api),
      BankPage(api: api),
      BlockchainPage(api: api),
    ];
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => pages[index]));
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) => _navigate(context, i),
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.send), label: "Sender"),
        BottomNavigationBarItem(icon: Icon(Icons.inbox), label: "Receiver"),
        BottomNavigationBarItem(icon: Icon(Icons.verified_user), label: "Authorizer"),
        BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: "Admin"),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: "Banks"),
        BottomNavigationBarItem(icon: Icon(Icons.link), label: "Blockchain"),
      ],
    );
  }
}