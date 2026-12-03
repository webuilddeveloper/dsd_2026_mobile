import 'package:dsd/license/certificate_data.dart';
import 'package:dsd/license/license_detail_page.dart';
import 'package:dsd/license/license_page.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'idcard': 'test-id'});
  });

  testWidgets('search and detail handle missing legacy fields', (tester) async {
    final requests = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: PageLicense(
          request: (url, _) async {
            requests.add(url);
            return [
              null,
              <String, dynamic>{
                'typeOfTrain': 1,
                'course': null,
                'site': 'Legacy training centre',
                'certificateNo': null,
                'certificateDate': null,
                'pathCer': null,
              },
            ];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'legacy');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Training results'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Course name unavailable'));
    await tester.pumpAndSettle();

    expect(find.text('Certificate file unavailable'), findsOneWidget);
    expect(find.text('Legacy training centre'), findsOneWidget);
    expect(find.text('Date of Issue'), findsOneWidget);
    expect(find.text('Download certificate'), findsNothing);
    expect(requests, [getCert]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('certificate remains visible when matching row has no PDF', (
    tester,
  ) async {
    final requests = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LicenseDetailPage(
          title: 'Training results',
          license: const {
            'typeOfTrain': '1',
            'course': 'Legacy certificate',
            'certificateNo': 'TEST-1',
            'certificateDate': '2026-05-07T05:48:20Z',
          },
          request: (url, _) async {
            requests.add(url);
            return [
              null,
              {'certificateNo': 'TEST-1', 'pathCer': '', 'traningId': null},
            ];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, [getCretTraining]);
    expect(find.text('Legacy certificate'), findsOneWidget);
    expect(find.text('07/05/2026'), findsOneWidget);
    expect(find.text('Certificate file unavailable'), findsOneWidget);
    expect(find.text('Download certificate'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('accepts either PDF field and rejects missing or invalid URLs', () {
    expect(certificatePdfUrl({'pathCer': null, 'pathCert': 'null'}), isNull);
    expect(certificatePdfUrl({'pathCer': '   '}), isNull);
    expect(certificatePdfUrl({'pathCer': '/invalid.pdf'}), isNull);
    expect(
      certificatePdfUrl({
        'pathCer': '',
        'pathCert': 'https://example.com/cert.pdf',
      }),
      'https://example.com/cert.pdf',
    );
  });
}
