import 'package:ai_food_calo_flutter/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login rejects an invalid email before navigating', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });
}
