// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:dsd/blank_page/webview.dart';
import 'package:dsd/main_popup.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('routes active announcements to their matching detail pages', (
    tester,
  ) async {
    final webView = _TestWebViewPlatform();
    WebViewPlatform.instance = webView;
    late http.Request popupRequest;
    await _openStartupPopups(
      tester,
      MockClient((request) async {
        popupRequest = request;
        return http.Response(
          jsonEncode({
            'status': 'S',
            'objectData': [
              {'title': 'Inactive', 'isActive': false, 'action': 'in'},
              {
                'title': 'External announcement',
                'isActive': true,
                'action': 'out',
                'linkUrl': 'https://example.com/announcement',
              },
              {
                'title': 'Internal announcement',
                'isActive': true,
                'action': 'in',
                'description': '<p>Training starts tomorrow</p>',
                'createDate': '20261126090000',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    expect(popupRequest.method, 'POST');
    expect(popupRequest.url.path, '/dsd-e-api/mainpopup/read');
    expect(jsonDecode(popupRequest.body), containsPair('limit', 10));
    expect(find.text('1 / 2'), findsNothing);
    final firstDot = find.bySemanticsLabel('Announcement 1');
    final secondDot = find.bySemanticsLabel('Announcement 2');
    expect(firstDot, findsOneWidget);
    expect(
      tester.getSize(firstDot).width,
      greaterThan(tester.getSize(secondDot).width),
    );
    expect(find.text('Press Release'), findsNothing);
    expect(find.text('View details'), findsNothing);
    await tester.tap(find.text('External announcement'));
    await tester.pumpAndSettle();
    expect(find.byType(WebViewPage), findsOneWidget);
    expect(webView.loadedUri, Uri.parse('https://example.com/announcement'));

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    await tester.tap(secondDot);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(secondDot).width,
      greaterThan(tester.getSize(firstDot).width),
    );
    await tester.tap(find.text('Internal announcement'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Internal announcement'),
      ),
      findsOneWidget,
    );
    expect(find.text('Date of posting 26/11/2026'), findsOneWidget);
    expect(
      find.text('Training starts tomorrow', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('hides the popup for today and shows it again the next day', (
    tester,
  ) async {
    var requests = 0;
    MockClient client() => MockClient((_) async {
      requests++;
      return http.Response(
        '{"status":"S","objectData":[{"title":"Announcement","action":"in"}]}',
        200,
      );
    });

    await _openStartupPopups(tester, client());
    final hideToday = find.text('Don’t show again today');
    await tester.tap(hideToday);
    await tester.pumpAndSettle();
    await tester.tap(hideToday);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await _openStartupPopups(tester, client());
    expect(requests, 2);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(hideToday);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await _openStartupPopups(tester, client());
    expect(requests, 2);
    expect(find.byType(Dialog), findsNothing);

    final preferences = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    await preferences.setString(
      'main_popup_hidden_on',
      yesterday.toIso8601String(),
    );
    await _openStartupPopups(tester, client());
    expect(requests, 3);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('the close button follows portrait and landscape images', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 500);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const portrait = 'https://example.com/portrait.png';
    const landscape = 'https://example.com/landscape.png';
    _cachePopupImage(portrait, 600, 800);
    _cachePopupImage(landscape, 800, 400);

    await _openStartupPopups(
      tester,
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'status': 'S',
            'objectData': [
              {'title': 'Portrait', 'imageUrl': portrait},
              {'title': 'Landscape', 'imageUrl': landscape},
            ],
          }),
          200,
        ),
      ),
    );

    final image = find.byType(Image);
    final close = find.byIcon(Icons.close);
    final checkbox = find.byType(Checkbox);
    final portraitRect = tester.getRect(image);
    expect(portraitRect.width / portraitRect.height, closeTo(0.75, 0.01));
    expect(tester.getCenter(close).dy, closeTo(portraitRect.top, 1));
    expect(tester.getCenter(close).dx, closeTo(portraitRect.right, 10));
    expect(tester.getTopLeft(checkbox).dy, greaterThan(portraitRect.bottom));

    await tester.fling(image, const Offset(-220, 0), 1000);
    await tester.pumpAndSettle();

    final landscapeRect = tester.getRect(image);
    expect(landscapeRect.width / landscapeRect.height, closeTo(2, 0.01));
    expect(landscapeRect.height, lessThan(portraitRect.height));
    expect(landscapeRect.width, greaterThan(portraitRect.width));
    expect(tester.getCenter(close).dy, closeTo(landscapeRect.top, 1));
    expect(tester.getCenter(close).dx, closeTo(landscapeRect.right, 10));
    expect(tester.getTopLeft(checkbox).dy, greaterThan(landscapeRect.bottom));

    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('keeps the home page usable if the popup request fails', (
    tester,
  ) async {
    await _openStartupPopups(
      tester,
      MockClient((_) async => http.Response('', 503)),
    );

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('shows a spinner until the announcement image is ready', (
    tester,
  ) async {
    const url = 'https://example.com/slow-popup.png';
    final pendingImage = Completer<ImageInfo>();
    PaintingBinding.instance.imageCache.putIfAbsent(
      const NetworkImage(url),
      () => OneFrameImageStreamCompleter(pendingImage.future),
    );

    await _openStartupPopups(
      tester,
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'status': 'S',
            'objectData': [
              {'title': 'Loading announcement', 'imageUrl': url},
            ],
          }),
          200,
        ),
      ),
      settle: false,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading announcement'), findsNothing);
    expect(find.bySemanticsLabel('Announcement 1'), findsNothing);

    pendingImage.complete(_popupImageInfo(400, 200));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(RawImage), findsOneWidget);
  });
}

void _cachePopupImage(String url, int width, int height) {
  PaintingBinding.instance.imageCache.putIfAbsent(
    NetworkImage(url),
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(_popupImageInfo(width, height)),
    ),
  );
}

ImageInfo _popupImageInfo(int width, int height) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawPaint(ui.Paint()..color = Colors.white);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  picture.dispose();
  return ImageInfo(image: image);
}

Future<void> _openStartupPopups(
  WidgetTester tester,
  MockClient client, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: Text('Home'))),
  );
  http.runWithClient(
    () => showStartupPopups(tester.element(find.text('Home'))),
    () => client,
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }
}

class _TestWebViewPlatform extends WebViewPlatform {
  Uri? loadedUri;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _TestWebViewController(params, (uri) => loadedUri = uri);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _TestWebViewWidget(params);
}

class _TestWebViewController extends PlatformWebViewController {
  _TestWebViewController(super.params, this.onLoad) : super.implementation();

  final ValueChanged<Uri> onLoad;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async =>
      onLoad(params.uri);
}

class _TestWebViewWidget extends PlatformWebViewWidget {
  _TestWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
