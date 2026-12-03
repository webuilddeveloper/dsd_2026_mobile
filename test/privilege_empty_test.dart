import 'dart:async';

import 'package:dsd/privilege/privilege_all.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('coming soon appears only after an empty response', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final pending = Completer<List<dynamic>>();
    var listRequests = 0;
    final comingSoon = find.text('Coming soon');

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: MaterialApp(
          home: PrivilegeAll(
            request: (url, _) async {
              if (url.endsWith('/category/read')) return [];
              if (++listRequests == 1) return pending.future;
              return [];
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(comingSoon, findsNothing);

    pending.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(comingSoon, findsNothing);
    expect(find.text('Failed to load data'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(comingSoon, findsOneWidget);
    expect(find.text('Your benefits'), findsOneWidget);
    expect(
      find.image(
        const AssetImage('assets/DSD/imgs/privilege_coming_soon.webp'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.card_giftcard_rounded), findsNothing);
    expect(
      find.text('Check back here for special offers and benefits.'),
      findsOneWidget,
    );
    expect(find.text('Failed to load data'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
