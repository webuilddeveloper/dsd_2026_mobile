import 'dart:async';
import 'dart:ui' as ui;

import 'package:dsd/interests.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('edit waits for the saved selection and the category image', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    FlutterSecureStorage.setMockInitialValues({'profileCode': 'test-account'});
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);

    const url = 'https://example.com/interest.png';
    const provider = ResizeImage(
      NetworkImage(url),
      width: 80,
      height: 80,
      policy: ResizeImagePolicy.fit,
    );
    final key = await provider.obtainKey(ImageConfiguration.empty);
    final pendingImage = Completer<ImageInfo>();
    PaintingBinding.instance.imageCache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(pendingImage.future),
    );
    final selection = Completer<List<Map<String, dynamic>>>();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: MaterialApp(
          home: Interests(
            isEdit: true,
            request: (path, _) async {
              if (path.endsWith('readInterest')) return selection.future;
              return [
                {
                  'code': 'welding',
                  'title': 'งานเชื่อม',
                  'titleEN': 'Welding',
                  'imageUrl': url,
                },
              ];
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.text('Save'), findsNothing);

    selection.complete([
      {'isActive': true, 'trainingCategory': 'welding'},
    ]);
    await tester.pump();
    expect(find.byType(CircleAvatar), findsNothing);

    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawPaint(ui.Paint()..color = Colors.white);
    final picture = recorder.endRecording();
    pendingImage.complete(ImageInfo(image: picture.toImageSync(80, 80)));
    picture.dispose();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Welding'), findsOneWidget);
    final foreground =
        tester.widget<CircleAvatar>(find.byType(CircleAvatar)).foregroundImage;
    expect(await foreground?.obtainKey(ImageConfiguration.empty), key);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
