import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/match_switch.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The week's double (DEC-104) on the prediction: a ×2 mark, what it means, and a switch. Saving
/// moves it here; the server refuses when the doubled match has already kicked off.
class DoubleToggleRow extends StatelessWidget {
  const DoubleToggleRow({
    required this.isOn,
    required this.onToggle,
    super.key,
  });

  final bool isOn;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isOn ? NightMatchColors.accent : NightMatchColors.muted;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: isOn
              ? NightMatchColors.accent.withValues(alpha: 0.5)
              : NightMatchColors.faintLine,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MatchSpacing.medium),
        child: Row(
          children: [
            DoubleMark(color: color),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.matchDetailsDoubleTitle,
                    style: context.matchText.label.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isOn
                        ? l10n.matchDetailsDoubleOn
                        : l10n.matchDetailsDoubleOff,
                    style: context.matchText.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            MatchSwitch(
              value: isOn,
              onChanged: (_) => onToggle(),
              semanticLabel: l10n.matchDetailsDoubleTitle,
            ),
          ],
        ),
      ),
    );
  }
}

/// The round ×2 mark of the double, on the editor and on a locked prediction.
class DoubleMark extends StatelessWidget {
  const DoubleMark({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: 0.14),
      border: Border.all(color: color.withValues(alpha: 0.6)),
    ),
    child: SizedBox.square(
      dimension: 36,
      child: Center(
        child: Text(
          '×2',
          textDirection: TextDirection.ltr,
          style: context.matchText.digits.copyWith(fontSize: 15, color: color),
        ),
      ),
    ),
  );
}
