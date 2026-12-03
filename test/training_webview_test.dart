// ignore_for_file: depend_on_referenced_packages

import 'package:dsd/blank_page/webview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() {
  testWidgets('training web view retries the course URL after a page error', (
    tester,
  ) async {
    final platform = _TestPlatform();
    WebViewPlatform.instance = platform;
    final uri = Uri.parse('https://example.com/course?id=123');
    const loadingBackground = Color(0xFFF5F5EE);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(scaffoldBackgroundColor: loadingBackground),
        home: WebViewPage(
          title: 'Training',
          url: uri.toString(),
          showLoadErrors: true,
        ),
      ),
    );
    expect(platform.requests, [uri]);
    expect(platform.backgroundsAtRequest, [Colors.white]);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final loadingCover =
        find
            .ancestor(
              of: find.byType(LinearProgressIndicator),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is ColoredBox && widget.color == loadingBackground,
              ),
            )
            .first;
    final coverWidget = tester.widget(loadingCover);
    final body = find.byWidgetPredicate(
      (widget) => widget is Stack && widget.children.contains(coverWidget),
    );
    expect(tester.getSize(loadingCover), tester.getSize(body));

    final firstLoad = platform.delegate;
    HttpResponseError unavailable(Uri url) => HttpResponseError(
      request: WebResourceRequest(uri: url),
      response: WebResourceResponse(uri: url, statusCode: 503),
    );

    firstLoad.httpError(unavailable(uri.resolve('/image.png')));
    await tester.pump();
    expect(find.text('Retry'), findsNothing);

    firstLoad.httpError(unavailable(uri));
    firstLoad.pageFinished(uri.toString());
    await tester.pump();
    expect(
      find.text('The training registration page is unavailable right now.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(platform.requests, [uri, uri]);
    expect(platform.backgroundsAtRequest, [Colors.white, Colors.white]);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    firstLoad.httpError(unavailable(uri));
    platform.delegate.pageFinished(uri.toString());
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Retry'), findsNothing);

    platform.delegate.pageStarted(uri.toString());
    platform.delegate.resourceError(
      const WebResourceError(
        errorCode: -2,
        description: 'Host lookup failed',
        isForMainFrame: true,
      ),
    );
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
  });
}

class _TestPlatform extends WebViewPlatform {
  final requests = <Uri>[];
  final backgroundsAtRequest = <Color?>[];
  late _TestDelegate delegate;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _TestController(params, requests, backgroundsAtRequest);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => delegate = _TestDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _TestWidget(params);
}

class _TestController extends PlatformWebViewController {
  _TestController(super.params, this.requests, this.backgroundsAtRequest)
    : super.implementation();

  final List<Uri> requests;
  final List<Color?> backgroundsAtRequest;
  Color? background;

  @override
  Future<void> setBackgroundColor(Color color) async {
    background = color;
  }

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate delegate,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    requests.add(params.uri);
    backgroundsAtRequest.add(background);
  }
}

class _TestDelegate extends PlatformNavigationDelegate {
  _TestDelegate(super.params) : super.implementation();

  late HttpResponseErrorCallback httpError;
  late WebResourceErrorCallback resourceError;
  late PageEventCallback pageStarted;
  late PageEventCallback pageFinished;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback callback,
  ) async {}

  @override
  Future<void> setOnPageStarted(PageEventCallback callback) async {
    pageStarted = callback;
  }

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback callback) async {
    resourceError = callback;
  }

  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback callback) async {
    httpError = callback;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async {
    pageFinished = callback;
  }
}

class _TestWidget extends PlatformWebViewWidget {
  _TestWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
