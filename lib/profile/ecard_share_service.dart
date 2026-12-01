import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Supported ways to deliver a captured E-Card to LINE or other apps.
enum ECardShareOutcome {
  sentDirectlyToLine,
  openedShareSheet,
  openedLineTextShare,
}

class ECardShareService {
  static const MethodChannel _channel = MethodChannel(
    'td.webuild.dsd.ecert/line_share',
  );

  /// Saves captured PNG bytes into a dedicated cache subdirectory so both
  /// `share_plus` and Android's `ECardFileProvider` can grant read access.
  static Future<File> saveCardPng(
    Uint8List pngBytes, {
    Future<Directory> Function()? tempDirProvider,
  }) async {
    final baseDir = await (tempDirProvider ?? getTemporaryDirectory)();
    final ecardDir = Directory('${baseDir.path}/ecard');
    if (!await ecardDir.exists()) {
      await ecardDir.create(recursive: true);
    }

    // Clean stale captures to keep cache tidy.
    try {
      await for (final entity in ecardDir.list()) {
        if (entity is File && entity.path.endsWith('.png')) {
          await entity.delete();
        }
      }
    } catch (_) {}

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${ecardDir.path}/dsd_technician_ecard_$timestamp.png');
    await file.writeAsBytes(pngBytes, flush: true);
    return file;
  }

  /// Shares the rendered E-Card PNG image to LINE.
  ///
  /// Important: LINE on both iOS and Android rejects mixed payloads containing
  /// BOTH an image file and a text body ("ไม่สามารถแชร์ได้"). Therefore image
  /// shares send ONLY the PNG file (all technician details are already rendered
  /// on the E-Card itself).
  static Future<ECardShareOutcome> shareImageToLine({
    required Uint8List pngBytes,
    required String caption,
    Rect? sharePositionOrigin,
  }) async {
    final file = await saveCardPng(pngBytes);

    if (!kIsWeb && Platform.isAndroid) {
      try {
        final openedLine = await _channel.invokeMethod<bool>(
          'shareImageToLine',
          <String, dynamic>{'filePath': file.path},
        );
        if (openedLine == true) {
          return ECardShareOutcome.sentDirectlyToLine;
        }
      } on MissingPluginException {
        // Fallback to SharePlus below.
      } on PlatformException {
        // Fallback to SharePlus below.
      }
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return ECardShareOutcome.openedShareSheet;
  }

  /// Opens the platform share sheet with the E-Card PNG for any app (LINE,
  /// AirDrop, Messenger, Save Image, etc.).
  static Future<ECardShareOutcome> shareImageToSystemSheet({
    required Uint8List pngBytes,
    required String caption,
    Rect? sharePositionOrigin,
  }) async {
    final file = await saveCardPng(pngBytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return ECardShareOutcome.openedShareSheet;
  }

  /// Builds the official LINE universal share URL (`https://line.me/R/share?text=...`).
  static Uri buildLineTextShareUri(String message) {
    return Uri.https('line.me', '/R/share', {'text': message});
  }

  /// Builds the legacy native LINE app scheme URI (`line://msg/text/...`).
  static Uri buildLineSchemeUri(String message) {
    return Uri.parse('line://msg/text/${Uri.encodeComponent(message)}');
  }

  /// Opens LINE directly with formatted technician profile text.
  ///
  /// Tries `https://line.me/R/share?text=...` (official LINE Universal Link on
  /// iOS & Android), then `line://msg/text/...`, and finally falls back to the
  /// OS share sheet if neither URL can be launched.
  static Future<bool> shareTextDirectlyToLine(
    String message, {
    Rect? sharePositionOrigin,
    Future<bool> Function(Uri uri)? launcher,
    Future<void> Function(String text)? fallbackShare,
  }) async {
    Future<bool> tryOpen(Uri uri) async {
      try {
        if (launcher != null) return await launcher(uri);
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }

    if (await tryOpen(buildLineTextShareUri(message))) {
      return true;
    }

    if (await tryOpen(buildLineSchemeUri(message))) {
      return true;
    }

    try {
      if (fallbackShare != null) {
        await fallbackShare(message);
      } else {
        await SharePlus.instance.share(
          ShareParams(
            text: message,
            sharePositionOrigin: sharePositionOrigin,
          ),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
