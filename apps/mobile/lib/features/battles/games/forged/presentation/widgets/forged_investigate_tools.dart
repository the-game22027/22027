import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bottom_panel.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_tool_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the investigate screen while nothing is picked: what the card is, the time
/// bar, the lens answer if you used it, and the two tools: call the card clean, use the lens.
class ForgedInvestigateTools extends StatelessWidget {
  const ForgedInvestigateTools({
    required this.rivalName,
    required this.deadline,
    required this.totalTime,
    required this.lensNotice,
    required this.hasLens,
    required this.onCallClean,
    required this.onUseLens,
    super.key,
  });

  final String rivalName;
  final DateTime? deadline;
  final Duration? totalTime;
  final String? lensNotice;
  final bool hasLens;
  final VoidCallback onCallClean;
  final VoidCallback onUseLens;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ForgedBottomPanel(
      message: l10n.forgedInvestigateIntro(rivalName),
      hint: l10n.forgedInvestigateIntroHint,
      deadline: deadline,
      totalTime: totalTime,
      notice: lensNotice,
      children: [
        Row(
          children: [
            Expanded(
              child: ForgedToolButton(
                label: l10n.forgedCallClean,
                color: NightMatchColors.right,
                edge: NightMatchColors.right.withValues(alpha: .45),
                isDashed: false,
                onPressed: onCallClean,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ForgedToolButton(
                label: hasLens ? l10n.forgedLens : l10n.forgedLensUsed,
                color: hasLens
                    ? NightMatchColors.accent
                    : NightMatchColors.muted,
                edge: hasLens
                    ? NightMatchColors.accent.withValues(alpha: .55)
                    : NightMatchColors.faintLine,
                onPressed: hasLens ? onUseLens : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
