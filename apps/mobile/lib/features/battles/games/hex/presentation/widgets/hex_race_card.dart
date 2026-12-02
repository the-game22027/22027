import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_painter.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_style.dart';

/// What a notice in the race card is about: a right name with the wrong letter (accent), a
/// wrong name (red), a cleared cell (accent), or the server's random pick (plain).
enum HexNoticeTone { letter, wrong, clear, info }

class HexNotice {
  const HexNotice(this.text, this.tone, {this.badge});

  final String text;
  final HexNoticeTone tone;
  final String? badge;
}

/// The race (`HexRace`, `HexWrongLetter`, `HexLocked`): the cell's letter, the question, and
/// what just happened.
class HexRaceCard extends StatelessWidget {
  const HexRaceCard({
    required this.letter,
    required this.subLabel,
    required this.question,
    required this.isLocked,
    required this.isCleared,
    this.notice,
    this.rivalLockLine,
    super.key,
  });

  final String letter;
  final String subLabel;
  final String question;
  final bool isLocked;
  final bool isCleared;
  final HexNotice? notice;

  /// "كريم جاوب غلط ومقفول 2ث · فرصتك!" while the rival is locked out.
  final String? rivalLockLine;

  @override
  Widget build(BuildContext context) {
    final noticeColor = switch (notice?.tone) {
      HexNoticeTone.wrong => NightMatchColors.wrong,
      HexNoticeTone.letter || HexNoticeTone.clear => NightMatchColors.accent,
      _ => NightMatchColors.ink,
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: isLocked
              ? NightMatchColors.wrong
              : isCleared
              ? NightMatchColors.accent
              : NightMatchColors.accent.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 48,
                child: CustomPaint(
                  painter: HexCellPainter(
                    HexCellStyle(
                      fill: NightMatchColors.accent,
                      stroke: Color.lerp(
                        NightMatchColors.accent,
                        NightMatchColors.ink,
                        0.8,
                      )!,
                      strokeWidth: 2,
                      letterColor: NightMatchColors.onAccent,
                    ),
                    HexBoardGeometry.result,
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: context.matchText.headline.copyWith(
                        fontSize: 24,
                        height: 1,
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subLabel,
                      style: context.matchText.label.copyWith(
                        fontSize: 11.5,
                        color: isCleared
                            ? NightMatchColors.accent
                            : NightMatchColors.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      question,
                      style: context.matchText.headline.copyWith(
                        fontSize: 21,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (notice != null) ...[
            const SizedBox(height: MatchSpacing.small),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: MatchSpacing.small,
                ),
                decoration: BoxDecoration(
                  color: notice!.tone == HexNoticeTone.info
                      ? NightMatchColors.raised
                      : noticeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(MatchRadius.small + 2),
                  border: Border.all(
                    color: notice!.tone == HexNoticeTone.info
                        ? NightMatchColors.chalk.withValues(alpha: 0.18)
                        : noticeColor.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        notice!.text,
                        style: context.matchText.caption.copyWith(
                          fontSize: 12,
                          height: 1.45,
                          color: noticeColor,
                        ),
                      ),
                    ),
                    if (notice!.badge != null) ...[
                      const SizedBox(width: MatchSpacing.small),
                      Text(
                        notice!.badge!,
                        style: context.matchText.digits.copyWith(
                          fontSize: 12,
                          color: noticeColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (rivalLockLine != null) ...[
            const SizedBox(height: MatchSpacing.small),
            Text(
              rivalLockLine!,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(
                fontSize: 11.5,
                color: NightMatchColors.rival,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
