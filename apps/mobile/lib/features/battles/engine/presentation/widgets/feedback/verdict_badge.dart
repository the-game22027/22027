import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The server's verdict on an answer, as a ✓ or ✕ on a round disc that pops in when it first
/// shows; the ✕ turns into place as it lands. Read out as «إجابة صح» / «إجابة غلط». [color]
/// fills a right badge with the player's colour (green for me, orange for the rival); a wrong
/// badge is always red. It only ever shows a verdict the server sent.
class VerdictBadge extends StatelessWidget {
  const VerdictBadge({
    required this.isRight,
    this.color = NightMatchColors.right,
    this.size = 22,
    this.isAnimated = true,
    super.key,
  });

  final bool isRight;
  final Color color;
  final double size;

  /// False for a verdict already shown once: it then shows at rest.
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: isRight
          ? l10n.battleAnswerRightLabel
          : l10n.battleAnswerWrongLabel,
      child: PopIn(
        fromScale: 0,
        overshootScale: 1.2,
        duration: const Duration(milliseconds: 320),
        startTurns: isRight ? 0 : -0.15,
        isAnimated: isAnimated,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isRight ? color : NightMatchColors.wrong,
            shape: BoxShape.circle,
            // A rim in the card's colour keeps the badge apart from a crest it sits on.
            border: Border.all(color: NightMatchColors.card, width: 1.5),
          ),
          child: AppIcon(
            isRight ? AppIcons.tickHeavy : AppIcons.crossSmall,
            size: size * 0.56,
            color: isRight ? NightMatchColors.onAccent : NightMatchColors.ink,
          ),
        ),
      ),
    );
  }
}
