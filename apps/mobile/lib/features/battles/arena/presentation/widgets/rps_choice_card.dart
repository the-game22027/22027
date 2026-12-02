import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The name of a throw ("حجرة", "ورقة", "مقص").
String describeRockPaperScissorsChoice(
  RockPaperScissorsChoice choice,
  AppLocalizations l10n,
) => switch (choice) {
  RockPaperScissorsChoice.rock => l10n.rpsRock,
  RockPaperScissorsChoice.paper => l10n.rpsPaper,
  RockPaperScissorsChoice.scissors ||
  RockPaperScissorsChoice.unknown => l10n.rpsScissors,
};

AppIcons findIconOfRockPaperScissorsChoice(RockPaperScissorsChoice choice) =>
    switch (choice) {
      RockPaperScissorsChoice.rock => AppIcons.rpsRock,
      RockPaperScissorsChoice.paper => AppIcons.rpsPaper,
      RockPaperScissorsChoice.scissors ||
      RockPaperScissorsChoice.unknown => AppIcons.rpsScissors,
    };

/// One throw on a card (artboards `GridRps`, `GridRpsResult`): its drawing and name, and under
/// them whose throw it is on the result. A lit card wears [color] with a glow; a dimmed one is the
/// throw that lost.
class RpsChoiceCard extends StatelessWidget {
  const RpsChoiceCard({
    required this.choice,
    this.isLit = false,
    this.isDimmed = false,
    this.color = NightMatchColors.accent,
    this.owner,
    this.onTap,
    this.iconSize = 48,
    this.labelSize = 17,
    super.key,
  });

  final RockPaperScissorsChoice choice;
  final bool isLit;
  final bool isDimmed;

  /// The lit colour, and the drawing's colour on the result.
  final Color color;

  /// "أنت" or the rival's name, on the result only.
  final String? owner;
  final VoidCallback? onTap;
  final double iconSize;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = isLit || owner != null ? color : NightMatchColors.ink;
    final radius = BorderRadius.circular(22);
    return Opacity(
      opacity: isDimmed ? 0.7 : 1,
      child: Semantics(
        button: onTap != null,
        selected: isLit,
        child: DecoratedBox(
          // The artboard's glow: no offset, unlike a Material elevation shadow.
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: isLit
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: isLit
                ? NightMatchColors.raisedHigh
                : NightMatchColors.raised,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: isLit
                  ? BorderSide(color: color, width: 2)
                  : const BorderSide(color: NightMatchColors.line),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    findIconOfRockPaperScissorsChoice(choice),
                    size: iconSize,
                    color: ink,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    describeRockPaperScissorsChoice(choice, l10n),
                    style: context.matchText.label.copyWith(
                      fontSize: labelSize,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  if (owner != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      owner!,
                      style: context.matchText.caption.copyWith(
                        fontSize: 12,
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
