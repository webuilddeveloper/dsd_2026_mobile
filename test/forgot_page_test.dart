import 'dart:convert';

import 'package:dsd/forgot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  for (final error
      in {
        'email not found.': 'ไม่พบอีเมล',
        'Mail delivery failed.': 'ส่งอีเมลไม่สำเร็จ',
      }.entries) {
    testWidgets('shows the right message for ${error.key}', (tester) async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'status': 'E', 'message': error.key}),
          200,
        );
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(const MaterialApp(home: ForgotPage()));
        await tester.enterText(find.byType(TextFormField), 'test@example.com');

        final submit = find.widgetWithText(ElevatedButton, 'Confirm Email');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();
      }, () => client);

      expect(find.text(error.value), findsOneWidget);
    });
  }
}
