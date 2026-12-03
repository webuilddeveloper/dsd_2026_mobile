// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:dsd/menu.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'logout refreshes the home header after clearing secure storage',
    (tester) async {
      final platform = _DelayedStorage();
      final previousPlatform = FlutterSecureStoragePlatform.instance;
      FlutterSecureStoragePlatform.instance = platform;
      addTearDown(
        () => FlutterSecureStoragePlatform.instance = previousPlatform,
      );
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(640, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            ChangeNotifierProvider(
              create: (_) => LocaleProvider(),
              child: const MaterialApp(home: Menu()),
            ),
          );

          final accountName = find.text('Test Account');
          final guestHeader = find.text('You are not logged in.');
          await tester.pump();
          expect(accountName, findsOneWidget);

          await tester.tap(find.text('Profile'));
          await tester.pump();
          final logout = find.text('Log out');
          await tester.ensureVisible(logout);
          await tester.tap(logout);
          await tester.pump();

          expect(platform.deleteCalls, 1);
          expect(guestHeader, findsNothing);
          expect(
            await const FlutterSecureStorage().read(key: 'profileCode'),
            'test-account',
          );

          platform.finishDeleting.complete();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          expect(guestHeader, findsOneWidget);
          expect(accountName, findsNothing);
          expect(
            await const FlutterSecureStorage().read(key: 'profileCode'),
            isNull,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        },
        () => MockClient(
          (_) async => http.Response('{"status":"S","objectData":[]}', 200),
        ),
      );
    },
  );
}

class _DelayedStorage extends FlutterSecureStoragePlatform {
  final finishDeleting = Completer<void>();
  final values = {
    'profileCode': 'test-account',
    'profileCategory': 'thaid',
    'profileFirstName': 'Test',
    'profileLastName': 'Account',
  };
  int deleteCalls = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => values[key];

  @override
  Future<void> deleteAll({required Map<String, String> options}) async {
    deleteCalls++;
    await finishDeleting.future;
    values.clear();
  }
}
