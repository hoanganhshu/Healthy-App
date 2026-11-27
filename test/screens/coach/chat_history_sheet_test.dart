import 'package:ai_food_calo_flutter/core/theme/app_theme.dart';
import 'package:ai_food_calo_flutter/screens/coach/widgets/chat_history_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('clear is disabled while a reply is in flight', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: ChatHistorySheet(canClear: false)),
      ),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Clear all'),
    );
    expect(button.onPressed, isNull);
  });
  testWidgets('new chat action invokes the supplied callback', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var newChat = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ChatHistorySheet(onNewChat: () => newChat = true)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Chat'));
    expect(newChat, isTrue);
  });
}
