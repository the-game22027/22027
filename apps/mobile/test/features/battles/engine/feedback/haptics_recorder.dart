import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every haptic the app plays from now on in this test, by its Flutter name (`lightImpact`,
/// `mediumImpact`, `heavyImpact`, `selectionClick`), in order.
List<String> recordHaptics(WidgetTester tester) {
  final played = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      final type = call.arguments as String? ?? 'vibrate';
      played.add(type.replaceFirst('HapticFeedbackType.', ''));
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return played;
}
