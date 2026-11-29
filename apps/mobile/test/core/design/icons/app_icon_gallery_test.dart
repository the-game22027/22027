import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/icon_gallery.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      'every icon draws at 20, 24 and 32 points in ${locale.languageCode}',
      (tester) async {
        await pumpIconGallery(tester, locale);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/icon_gallery_${locale.languageCode}.png'),
        );
      },
    );
  }
}
