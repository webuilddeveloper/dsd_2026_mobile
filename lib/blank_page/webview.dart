import 'dart:async';

import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewPage extends StatefulWidget {
  final String url;
  final String title;
  final double titleFontSize;
  final bool showLoadErrors;

  const WebViewPage({
    super.key,
    required this.url,
    required this.title,
    this.titleFontSize = 16,
    this.showLoadErrors = false,
  });

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late WebViewController _controller;
  Timer? _loadTimeout;
  bool _loading = false;
  bool _loadFailed = false;

  void goBack() {
    Navigator.pop(context, false);
  }

  @override
  void initState() {
    super.initState();

    _loadPage();
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    super.dispose();
  }

  Future<void> _loadPage() async {
    final controller = _controller = WebViewController();
    if (!widget.showLoadErrors) {
      controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(widget.url));
      return;
    }

    bool isCurrentLoad() => mounted && identical(controller, _controller);

    void showError() {
      if (!isCurrentLoad() || _loadFailed) return;
      _loadTimeout?.cancel();
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }

    void startLoading() {
      _loading = true;
      _loadTimeout?.cancel();
      _loadTimeout = Timer(const Duration(seconds: 30), showError);
    }

    _loadFailed = false;
    startLoading();

    try {
      final url = Uri.parse(widget.url);
      var pageUrl = url;
      await controller.setBackgroundColor(Colors.white);
      if (!isCurrentLoad()) return;
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (!isCurrentLoad()) return;
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (isCurrentLoad() && request.isMainFrame) {
              pageUrl = Uri.tryParse(request.url) ?? pageUrl;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            if (!isCurrentLoad() || _loadFailed) return;
            pageUrl = Uri.tryParse(url) ?? pageUrl;
            setState(startLoading);
          },
          onPageFinished: (url) {
            if (!isCurrentLoad() || !_loading || Uri.tryParse(url) != pageUrl) {
              return;
            }
            _loadTimeout?.cancel();
            setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) showError();
          },
          onHttpError: (error) {
            final failedUrl = error.request?.uri ?? error.response?.uri;
            // Android reports subresources too. WebKit reports navigation
            // responses without a URL, so only use those while loading.
            if (failedUrl == pageUrl || (failedUrl == null && _loading)) {
              showError();
            }
          },
        ),
      );
      if (isCurrentLoad() && !_loadFailed) await controller.loadRequest(url);
    } catch (_) {
      showError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    return Scaffold(
      appBar: appBar(
        title: widget.title,
        titleFontSize: widget.titleFontSize,
        backBtn: true,
        rightBtn: false,
        backAction: () => goBack(),
      ),
      body:
          _loadFailed
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        language.trainingWebsiteLoadFailed,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed:
                            () => setState(() {
                              _loadPage();
                            }),
                        child: Text(language.calendarRetry),
                      ),
                    ],
                  ),
                ),
              )
              : Stack(
                fit: StackFit.expand,
                children: [
                  WebViewWidget(
                    key: ObjectKey(_controller),
                    controller: _controller,
                  ),
                  if (_loading)
                    ColoredBox(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: const Align(
                        alignment: Alignment.topCenter,
                        child: LinearProgressIndicator(),
                      ),
                    ),
                ],
              ),
    );
  }
}
