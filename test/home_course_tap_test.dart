import 'package:dsd/blank_page/webview.dart';
import 'package:dsd/home.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final hasId in [true, false]) {
    testWidgets('tapping a home course card handles registration ID $hasId', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({'app_locale': 'en'});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(430, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final observer = _RouteObserver();

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => LocaleProvider(),
          child: MaterialApp(
            navigatorObservers: [observer],
            home: HomePage(
              onTabChange: (_) {},
              request:
                  (url, _) async =>
                      url.endsWith('/readAPI')
                          ? [
                            {
                              'trainingId': hasId ? 123 : null,
                              'course': 'Example course',
                              'period': 12,
                            },
                          ]
                          : [],
            ),
          ),
        ),
      );
      await tester.pump();
      final course = find.text('Example course');
      await tester.ensureVisible(course);
      await tester.pump();
      await tester.tap(course);

      if (hasId) {
        final route = observer.lastRoute! as MaterialPageRoute<void>;
        final page = route.builder(tester.element(course)) as WebViewPage;
        expect(Uri.parse(page.url).queryParameters['TRAINING_ID'], '123');
        expect(page.showLoadErrors, isTrue);
      } else {
        await tester.pump();
        expect(
          find.text('Registration details are unavailable for this course.'),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

class _RouteObserver extends NavigatorObserver {
  Route<dynamic>? lastRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) lastRoute = route;
  }
}
