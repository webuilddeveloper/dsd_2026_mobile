import 'package:dsd/policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'profileCode': 'account-a',
      'profileFirstName': 'Test',
    });
  });
  Future<void> open(
    WidgetTester tester,
    Future<dynamic> Function(String, dynamic) request,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PolicyPage(
          nextPage: const Scaffold(body: Text('Destination')),
          request: request,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> policy({bool short = false, bool? isRequired}) => {
    'status': 'S',
    'objectData': [
      {
        'code': 'policy-1',
        'title': 'เงื่อนไขการใช้งาน',
        if (isRequired != null) 'isRequired': isRequired,
        'description':
            short
                ? '<p>ข้อกำหนด</p>'
                : List.generate(
                  80,
                  (i) =>
                      '<p>ข้อกำหนดข้อที่ $i โปรดอ่านรายละเอียดก่อนยอมรับ</p>',
                ).join(),
      },
    ],
  };

  testWidgets(
    'jump scrolls to bottom but does not check consent automatically',
    (tester) async {
      dynamic posted;
      await open(tester, (url, body) async {
        if (url.endsWith('read')) {
          expect(body['username'], 'account-a');
          return policy(isRequired: true);
        }
        posted = body;
        return {'status': 'S'};
      });
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).enabled,
        false,
      );
      await tester.tap(find.text('เลื่อนไปท้ายเงื่อนไข'));
      await tester.pumpAndSettle();
      final tile = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(tile.enabled, true);
      expect(tile.value, false);
      final next = find.widgetWithText(ElevatedButton, 'Next');
      expect(tester.widget<ElevatedButton>(next).onPressed, isNull);
      final scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(scroll.controller!.position.extentAfter, lessThanOrEqualTo(10));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      expect(tester.widget<ElevatedButton>(next).onPressed, isNotNull);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(posted['username'], 'account-a');
      expect(posted['reference'], 'policy-1');
      expect(posted['isActive'], true);
      expect(find.text('Destination'), findsOneWidget);
    },
  );

  testWidgets('a previous acceptance cannot bypass a new required policy', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'policyAccepted:account-a': true});
    await open(tester, (_, _) async => policy(short: true, isRequired: true));
    expect(find.text('Destination'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Next'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('short policy enables checkbox without unnecessary scrolling', (
    tester,
  ) async {
    await open(tester, (_, __) async => policy(short: true));
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).enabled,
      true,
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );
  });

  testWidgets('failed acceptance does not mark the account as accepted', (
    tester,
  ) async {
    await open(
      tester,
      (url, _) async =>
          url.endsWith('read')
              ? policy(short: true)
              : {'status': 'E', 'message': 'บันทึกไม่สำเร็จ'},
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('Destination'), findsNothing);
  });

  testWidgets(
    'server returning no pending policy proceeds without consent write',
    (tester) async {
      await open(tester, (url, _) async {
        expect(url.endsWith('read'), true);
        return {'status': 'S', 'objectData': []};
      });
      expect(find.text('Destination'), findsOneWidget);
    },
  );

  testWidgets('an optional policy can be skipped without recording consent', (
    tester,
  ) async {
    final requests = <String>[];
    await open(tester, (url, _) async {
      requests.add(url.split('/').last);
      return policy(isRequired: false);
    });
    final next = find.widgetWithText(ElevatedButton, 'Next');
    expect(tester.widget<ElevatedButton>(next).onPressed, isNotNull);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Destination'), findsOneWidget);
    expect(requests, ['read']);
  });

  testWidgets(
    'skipping an optional policy still checks the next required one',
    (tester) async {
      final writes = <String>[];
      await open(tester, (url, body) async {
        if (url.endsWith('read')) {
          return {
            'status': 'S',
            'objectData': [
              {
                'code': 'optional',
                'title': 'Optional terms',
                'description': 'Optional',
                'isRequired': false,
              },
              {
                'code': 'required',
                'title': 'Required terms',
                'description': 'Required',
                'isRequired': true,
              },
            ],
          };
        }
        writes.add(body['reference'] as String);
        return {'status': 'S'};
      });

      final next = find.widgetWithText(ElevatedButton, 'Next');
      expect(find.text('Optional terms'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();

      expect(find.text('Required terms'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(next).onPressed, isNull);
      expect(writes, isEmpty);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();

      expect(writes, ['required']);
      expect(find.text('Destination'), findsOneWidget);
    },
  );
}
