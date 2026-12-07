import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_painters.dart';

/// Who placed a slot on the pitch (`LineupPlay.dc.html`).
enum LineupSlotOwner { none, me, rival, shown }

/// One slot as drawn on the pitch in either live play or the post-round reveal.
class LineupPitchSlotData {
  const LineupPitchSlotData({
    required this.line,
    required this.label,
    required this.owner,
    this.isCaptain = false,
    this.isRevealed = false,
    this.shirtNumber,
    this.hintLetter,
  });

  final String line;
  final String label;
  final LineupSlotOwner owner;
  final bool isCaptain;
  final bool isRevealed;
  final int? shirtNumber;
  final String? hintLetter;
}

/// One node on the pitch formation: circle (shirt/number/letter/`?`), captain badge and label.
class LineupPitchSlotNode extends StatelessWidget {
  const LineupPitchSlotNode({required this.slot, super.key});

  final LineupPitchSlotData slot;

  @override
  Widget build(BuildContext context) {
    final hasOwner = slot.owner != LineupSlotOwner.none;
    final hasHint = !slot.isRevealed && !hasOwner && slot.hintLetter != null;
    final fillColor = switch (slot.owner) {
      LineupSlotOwner.me => NightMatchColors.accent,
      LineupSlotOwner.rival => NightMatchColors.rival,
      LineupSlotOwner.shown => NightMatchColors.disabled,
      LineupSlotOwner.none =>
        slot.isRevealed
            ? NightMatchColors.raised
            : NightMatchColors.card.withValues(alpha: 0.95),
    };
    final labelColor = switch (slot.owner) {
      LineupSlotOwner.me => NightMatchColors.accent,
      LineupSlotOwner.rival => NightMatchColors.rival,
      LineupSlotOwner.shown => NightMatchColors.ink,
      LineupSlotOwner.none => NightMatchColors.muted,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CustomPaint(
                painter: LineupSlotCirclePainter(
                  fill: fillColor,
                  isDashed: !slot.isRevealed && !hasOwner && !hasHint,
                  borderColor: switch (slot.owner) {
                    LineupSlotOwner.me => NightMatchColors.accent,
                    LineupSlotOwner.rival => NightMatchColors.rival,
                    LineupSlotOwner.shown => NightMatchColors.disabled,
                    LineupSlotOwner.none =>
                      hasHint
                          ? NightMatchColors.accent.withValues(alpha: 0.6)
                          : NightMatchColors.chalk.withValues(alpha: 0.30),
                  },
                ),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: _buildCircleInner(context, hasOwner, hasHint),
                  ),
                ),
              ),
              if (slot.isCaptain)
                Positioned(
                  top: -4,
                  right: 0,
                  child: Container(
                    width: 18,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: NightMatchColors.accent,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'C',
                      style: context.matchText.digits.copyWith(
                        fontSize: 10,
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        // A long name shrinks to fit the node's width; it is never cut.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            slot.label,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 11,
              color: labelColor,
              fontWeight: hasOwner || slot.isRevealed
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCircleInner(BuildContext context, bool hasOwner, bool hasHint) {
    if (slot.isRevealed) {
      final numColor = switch (slot.owner) {
        LineupSlotOwner.me ||
        LineupSlotOwner.rival => NightMatchColors.pitchNight,
        LineupSlotOwner.shown => NightMatchColors.ink,
        LineupSlotOwner.none => NightMatchColors.muted,
      };
      return Text(
        '${slot.shirtNumber ?? '-'}',
        style: context.matchText.digits.copyWith(fontSize: 15, color: numColor),
      );
    }
    if (hasOwner) {
      final iconColor = slot.owner == LineupSlotOwner.shown
          ? NightMatchColors.ink
          : NightMatchColors.pitchNight;
      return CustomPaint(
        size: const Size.square(20),
        painter: LineupMiniShirtPainter(iconColor),
      );
    }
    if (hasHint) {
      return Text(
        slot.hintLetter!,
        style: context.matchText.headline.copyWith(
          fontSize: 20,
          height: 1,
          color: NightMatchColors.accent,
        ),
      );
    }
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      isRtl ? '؟' : '?',
      style: context.matchText.headline.copyWith(
        fontSize: 18,
        height: 1,
        color: NightMatchColors.chalk.withValues(alpha: 0.30),
      ),
    );
  }
}
