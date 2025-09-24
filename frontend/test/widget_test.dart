import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:blockchain_poc/main.dart';

void main() {
  testWidgets('App loads and shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BlockchainApp());

    expect(find.text('Login'), findsOneWidget); // Adjust based on your LoginPage UI
  });
}