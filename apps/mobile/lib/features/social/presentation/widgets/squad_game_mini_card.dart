import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Compact 2+ group game tile ("وتنفع للمّة كمان": VAULT, THREAD on `SquadNext.dc.html`).
class SquadGameMiniCard extends StatelessWidget {
  const SquadGameMiniCard({
    required this.cardKey,
    required this.wordmark,
    required this.subtitle,
    required this.onTap,
    this.wordmarkColor = NightMatchColors.ink,
    this.underlineColor,
    this.glowColor,
    super.key,
  });

  final Key cardKey;
  final String wordmark;
  final String subtitle;
  final VoidCallback onTap;
  final Color wordmarkColor;
  final Color? underlineColor;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) => PressableBox(
    key: cardKey,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: underlineColor == null
                ? EdgeInsets.zero
                : const EdgeInsets.only(bottom: 3),
            decoration: underlineColor == null
                ? null
                : BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: underlineColor!, width: 2),
                    ),
                  ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                wordmark,
                style: context.matchText.digits.copyWith(
                  fontSize: 24,
                  height: 1.1,
                  letterSpacing: 1.2,
                  color: wordmarkColor,
                  shadows: glowColor == null
                      ? null
                      : [
                          Shadow(
                            blurRadius: 12,
                            color: glowColor!.withValues(alpha: 0.4),
                          ),
                        ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: context.matchText.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '2+',
              style: context.matchText.digits.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    ),
  );
}
