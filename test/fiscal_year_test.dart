import 'package:dsd/shared/fiscal_year.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:dsd/training/training_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('currentThaiFiscalYear', () {
    test('returns previous fiscal year on September 30', () {
      expect(currentThaiFiscalYear(DateTime(2026, 9, 30)), '2569');
    });

    test('rolls over to next fiscal year on October 1', () {
      expect(currentThaiFiscalYear(DateTime(2026, 10, 1)), '2570');
    });

    test('stays in fiscal year 2570 from October 2026 through September 2027', () {
      expect(currentThaiFiscalYear(DateTime(2026, 11, 30)), '2570');
      expect(currentThaiFiscalYear(DateTime(2026, 12, 31)), '2570');
      expect(currentThaiFiscalYear(DateTime(2027, 1, 1)), '2570');
      expect(currentThaiFiscalYear(DateTime(2027, 9, 30)), '2570');
    });

    test('rolls over to 2571 on October 1, 2027', () {
      expect(currentThaiFiscalYear(DateTime(2027, 10, 1)), '2571');
    });
  });

  testWidgets('TrainingAll sends current Thai fiscal year as keySearch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'th'});
    Map<String, dynamic>? capturedBody;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: MaterialApp(
          home: TrainingAll(
            request: (url, body) async {
              if (url.endsWith('readAPI')) {
                capturedBody = Map<String, dynamic>.from(body);
              }
              return [];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedBody, isNotNull);
    expect(capturedBody!['keySearch'], currentThaiFiscalYear());
    expect(tester.takeException(), isNull);
  });
}
