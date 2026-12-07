import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// A wide PNG (160 × 100) with a circle in the middle: if a widget stretches it, the circle
/// turns into an ellipse in the golden.
Future<Uint8List> createWidePhotoBytes(WidgetTester tester) async {
  final bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawRect(
        const ui.Rect.fromLTWH(0, 0, 160, 100),
        ui.Paint()..color = const ui.Color(0xFF3355AA),
      )
      ..drawCircle(
        const ui.Offset(80, 50),
        40,
        ui.Paint()..color = const ui.Color(0xFFFFD23F),
      );
    final image = await recorder.endRecording().toImage(160, 100);
    return image.toByteData(format: ui.ImageByteFormat.png);
  });
  return bytes!.buffer.asUint8List();
}

/// Image decoding runs outside the test's fake clock: let it finish, then draw the frame.
Future<void> waitForImages(WidgetTester tester) async {
  for (var attempt = 0; attempt < 5; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump();
  }
}
