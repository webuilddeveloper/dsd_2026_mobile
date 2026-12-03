import 'package:dsd/blank_page/format.dart';
import 'package:dsd/skilledLabor/testing.dart';
import 'package:dsd/training/training.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats ISO, compact, and Buddhist dates with Thai month names', () {
    for (final value in [
      '2026-12-08',
      '2026-12-08T00:30:00+07:00',
      20261208,
      '08/12/2569',
    ]) {
      expect(formatScheduleDate(value), '8 ธันวาคม 2569');
    }
    expect(formatScheduleDate(null), '-');
    expect(formatScheduleDate('2026-02-31'), '-');
  });

  for (final isTraining in [true, false]) {
    testWidgets(
      '${isTraining ? 'Training' : 'Testing'} filters the existing rows by site',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 800);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        final nameField = isTraining ? 'course' : 'testOccupationName';
        final dateField = isTraining ? 'dsdStartDate' : 'startDate';
        var calls = 0;
        Future<dynamic> request(String _, Map<String, dynamic> _) async {
          calls++;
          return [
            {
              nameField: 'First activity',
              'site': 'Office A',
              dateField: '2026-12-08',
            },
            {
              nameField: 'Second activity',
              'site': 'Office B',
              dateField: '2026-12-08',
            },
            {
              nameField: 'Third activity',
              'site': ' Office B ',
              dateField: '2026-12-08',
            },
            {nameField: 'No office activity', 'site': null, dateField: null},
          ];
        }

        await tester.pumpWidget(
          MaterialApp(
            home:
                isTraining
                    ? TrainingService(request: request)
                    : TestingPage(request: request),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('All organizations'), findsOneWidget);
        expect(find.text('First activity'), findsOneWidget);
        expect(find.text('8 ธันวาคม 2569'), findsWidgets);

        final dropdown = find.byType(MenuAnchor);
        final field = tester.getRect(dropdown);
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        final organization = find.widgetWithText(MenuItemButton, 'Office B');
        final firstOption = find.widgetWithText(
          MenuItemButton,
          'All organizations',
        );
        expect(tester.getTopLeft(firstOption).dy, greaterThan(field.bottom));
        expect(tester.getSize(organization).width, closeTo(field.width, 1));
        await tester.tap(organization);
        await tester.pumpAndSettle();
        expect(find.text('First activity'), findsNothing);
        expect(find.text('Second activity'), findsOneWidget);
        expect(find.text('Third activity'), findsOneWidget);

        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(MenuItemButton, 'All organizations'),
        );
        await tester.pumpAndSettle();
        expect(find.text('First activity'), findsOneWidget);
        expect(calls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
