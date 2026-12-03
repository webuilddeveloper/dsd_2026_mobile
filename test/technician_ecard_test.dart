import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/profile/ecard_share_service.dart';
import 'package:dsd/profile/technician_ecard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TechnicianECardData', () {
    test('masks 13-digit Thai national ID for PDPA privacy', () {
      const data = TechnicianECardData(
        profileCode: '202611300001',
        prefixName: 'นาย',
        firstName: 'สมชาย',
        lastName: 'ช่างเก่ง',
        idCard: '1100801234567',
        phone: '0812345678',
        email: 'somchai@example.com',
      );

      expect(data.fullName, 'นาย สมชาย ช่างเก่ง');
      expect(data.maskedIdCard, 'X-XXXX-XXXXX-56-7');
      expect(data.memberCodeDisplay, 'DSD-11300001');

      const hyphenCode = TechnicianECardData(profileCode: 'abc-def-497-421');
      expect(hyphenCode.memberCodeDisplay, 'DSD-497-421');
    });

    test(
      'buildShareMessage respects privacy toggles and omits raw ID card',
      () {
        const data = TechnicianECardData(
          profileCode: '99887766',
          firstName: 'สมชาย',
          lastName: 'ใจดี',
          idCard: '1100801234567',
          phone: '0812345678',
          email: 'somchai@example.com',
        );

        final certs = [
          {
            'typeOfTrain': '2',
            'course': 'ช่างไฟฟ้าภายในอาคาร ระดับ 1',
            'certificateNo': 'T-000101/2570',
          },
        ];

        final withPhoneOnly = data.buildShareMessage(
          certificates: certs,
          showPhone: true,
          showEmail: false,
        );
        expect(withPhoneOnly, contains('สมชาย ใจดี'));
        expect(withPhoneOnly, contains('ช่างไฟฟ้าภายในอาคาร ระดับ 1'));
        expect(withPhoneOnly, contains('0812345678'));
        expect(withPhoneOnly, isNot(contains('somchai@example.com')));
        expect(withPhoneOnly, isNot(contains('1100801234567')));

        final hiddenAll = data.buildShareMessage(
          certificates: certs,
          showPhone: false,
          showEmail: false,
        );
        expect(hiddenAll, isNot(contains('0812345678')));
        expect(hiddenAll, isNot(contains('somchai@example.com')));
      },
    );

    test('share caption uses the strongest credential actually present', () {
      const data = TechnicianECardData(profileCode: 'test-account');
      const cases = [
        (<int>[], 'บุคคลทั่วไป'),
        ([1], 'ช่างผู้ผ่านการฝึกอบรม'),
        ([2], 'ช่างผู้ผ่านการทดสอบฝีมือ'),
        ([1, 2], 'ช่างผู้ผ่านการฝึกอบรมและทดสอบฝีมือ'),
        ([3], 'ช่างที่ได้รับการรับรอง'),
        ([1, 2, 3], 'ช่างที่ได้รับการรับรอง'),
      ];

      for (final (types, status) in cases) {
        final caption = data.buildShareMessage(
          certificates: [
            for (final type in types) {'typeOfTrain': type},
          ],
          showPhone: false,
          showEmail: false,
        );
        expect(caption, contains('สถานะ: $status\n'));
      }
    });
  });

  group('ECardShareService', () {
    test(
      'tries https://line.me/R/share first, falls back to line:// and share sheet',
      () async {
        final attempted = <Uri>[];
        final result = await ECardShareService.shareTextDirectlyToLine(
          'สวัสดี DSD',
          launcher: (uri) async {
            attempted.add(uri);
            return uri.scheme == 'line';
          },
        );

        expect(result, isTrue);
        expect(attempted.length, 2);
        expect(attempted.first.host, 'line.me');
        expect(attempted.first.queryParameters['text'], 'สวัสดี DSD');
        expect(attempted.last.scheme, 'line');

        String? fallbackText;
        final fallbackResult = await ECardShareService.shareTextDirectlyToLine(
          'ข้อความสำรอง',
          launcher: (_) async => throw Exception('No LINE installed'),
          fallbackShare: (text) async => fallbackText = text,
        );
        expect(fallbackResult, isTrue);
        expect(fallbackText, 'ข้อความสำรอง');
      },
    );

    test(
      'saveCardPng writes PNG inside ecard dir and removes stale files',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('ecard_test_');
        addTearDown(() => tempDir.delete(recursive: true));

        final first = await ECardShareService.saveCardPng(
          Uint8List.fromList([1, 2, 3]),
          tempDirProvider: () async => tempDir,
        );
        expect(await first.exists(), isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 5));
        final second = await ECardShareService.saveCardPng(
          Uint8List.fromList([4, 5, 6, 7]),
          tempDirProvider: () async => tempDir,
        );
        expect(await second.exists(), isTrue);
        expect(await first.exists(), isFalse);
        expect(await second.readAsBytes(), [4, 5, 6, 7]);
      },
    );
  });

  testWidgets('AppBarHome displays E-Card badge and handles tap', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBarHome(
            name: 'สมชาย ช่างเก่ง',
            memberType: 'ช่างที่ได้รับการรับรอง',
            imageUrl: '',
            showECardBadge: true,
            onProfileTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.badge_rounded), findsOneWidget);
    await tester.tap(find.text('สมชาย ช่างเก่ง'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets(
    'TechnicianECardPage renders card, toggles theme/privacy, and triggers LINE share',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? sharedLineText;
      Uint8List? sharedPng;
      String? sharedImageCaption;
      final imageShared = Completer<void>();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('th', 'TH'),
          supportedLocales: const [Locale('th', 'TH'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: TechnicianECardPage(
            data: const TechnicianECardData(
              profileCode: '202611300099',
              prefixName: 'นาย',
              firstName: 'สมชาย',
              lastName: 'ช่างเก่ง',
              idCard: '1100801234567',
              phone: '0812345678',
              email: 'somchai@dsd.go.th',
            ),
            fetchCertificates:
                (_) async => [
                  {
                    'typeOfTrain': '1',
                    'course': 'การติดตั้งโซลาร์เซลล์',
                    'certificateNo': '06-000111/2570',
                  },
                  {
                    'typeOfTrain': '2',
                    'course': 'ช่างไฟฟ้าภายในอาคาร ระดับ 1',
                    'certificateNo': 'T-000222/2570',
                  },
                ],
            onShareImageToLine: ({
              required Uint8List pngBytes,
              required String caption,
              Rect? sharePositionOrigin,
            }) async {
              sharedPng = pngBytes;
              sharedImageCaption = caption;
              if (!imageShared.isCompleted) imageShared.complete();
              return ECardShareOutcome.sentDirectlyToLine;
            },
            onShareTextToLine: (message) async {
              sharedLineText = message;
              return true;
            },
          ),
        ),
      );

      // Let async certificate load settle (sheen AnimationController repeats, so use pump)
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('นาย สมชาย ช่างเก่ง'), findsOneWidget);
      expect(find.text('X-XXXX-XXXXX-56-7'), findsOneWidget);
      expect(find.text('1100801234567'), findsNothing);
      expect(find.text('ช่างผู้ผ่านการฝึกอบรมและทดสอบฝีมือ'), findsOneWidget);
      expect(find.text('ช่างฝีมือรับรอง'), findsNothing);
      expect(find.text('ช่างที่ได้รับการรับรอง'), findsNothing);
      expect(find.text('0812345678'), findsOneWidget);

      // Switch card themes
      await tester.tap(find.text('คาร์บอนโปร'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('ทองพรีเมียม'));
      await tester.pump(const Duration(milliseconds: 250));

      // Toggle email ON and phone OFF
      await tester.tap(find.text('แสดงเบอร์โทร'));
      await tester.pump();
      expect(find.text('0812345678'), findsNothing);

      await tester.tap(find.text('แสดงอีเมล'));
      await tester.pump();
      expect(find.text('somchai@dsd.go.th'), findsOneWidget);

      // Share text to LINE
      await tester.ensureVisible(find.text('ส่งข้อความเข้า LINE'));
      await tester.tap(find.text('ส่งข้อความเข้า LINE'));
      await tester.pump();
      expect(sharedLineText, isNotNull);
      expect(sharedLineText, contains('ช่างผู้ผ่านการฝึกอบรมและทดสอบฝีมือ'));
      expect(sharedLineText, contains('somchai@dsd.go.th'));
      expect(sharedLineText, isNot(contains('0812345678')));

      // Share captured PNG image to LINE
      await tester.ensureVisible(find.text('แชร์รูป E-Card ไปที่ LINE'));
      await tester.tap(find.text('แชร์รูป E-Card ไปที่ LINE'));
      await tester.pump();
      for (var i = 0; i < 40 && !imageShared.isCompleted; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }

      expect(sharedPng, isNotNull);
      expect(sharedPng!.length, greaterThan(100));
      // PNG magic header: 0x89 0x50 0x4E 0x47
      expect(sharedPng!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(sharedImageCaption, contains('นาย สมชาย ช่างเก่ง'));
      expect(tester.takeException(), isNull);
    },
  );
}
