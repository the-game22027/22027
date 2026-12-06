import 'package:flutter_test/flutter_test.dart';

/// The Squad's game scenes loop for ever; with motion off they stand still and the test can settle.
void turnMotionOff(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
