import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every icon at 20, 24 and 32 points on the Night match pitch, with its file name, in [locale]
/// (a directional icon is mirrored in English). Compiled SVGs load after the first frame, so the
/// picture waits for them.
Future<void> pumpIconGallery(WidgetTester tester, Locale locale) async {
  tester.view
    ..physicalSize = const Size(780, 3240)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildNightMatchTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Wrap(
            children: [for (final icon in AppIcons.values) _Cell(icon: icon)],
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pump();
}

class _Cell extends StatelessWidget {
  const _Cell({required this.icon});

  final AppIcons icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 130,
    height: 78,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final size in const [20.0, 24.0, 32.0]) ...[
                AppIcon(icon, size: size, color: NightMatchColors.ink),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            icon.fileName,
            maxLines: 2,
            style: context.matchText.caption.copyWith(fontSize: 9),
          ),
        ],
      ),
    ),
  );
}
