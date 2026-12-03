import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/dashed_border.dart';

/// How a row looks by what it is (artboard `ExclusiveReveal`).
class _RowLook {
  const _RowLook(
    this.background,
    this.border,
    this.verdict, {
    this.isDashed = false,
  });

  final Color background;
  final Color border;
  final Color verdict;
  final bool isDashed;
}

_RowLook _lookOf(ExclusiveRowKind kind) => switch (kind) {
  ExclusiveRowKind.clash => _RowLook(
    NightMatchColors.wrong.withValues(alpha: 0.08),
    NightMatchColors.wrong.withValues(alpha: 0.45),
    NightMatchColors.wrong,
  ),
  ExclusiveRowKind.exclusive => _RowLook(
    NightMatchColors.card,
    NightMatchColors.accent.withValues(alpha: 0.55),
    NightMatchColors.accent,
  ),
  ExclusiveRowKind.burned => _RowLook(
    NightMatchColors.rival.withValues(alpha: 0.07),
    NightMatchColors.rival.withValues(alpha: 0.5),
    NightMatchColors.rival,
  ),
  ExclusiveRowKind.readHit => _RowLook(
    NightMatchColors.card.withValues(alpha: 0),
    NightMatchColors.rival.withValues(alpha: 0.6),
    NightMatchColors.rival,
    isDashed: true,
  ),
  ExclusiveRowKind.readMiss => _RowLook(
    NightMatchColors.card.withValues(alpha: 0),
    NightMatchColors.faintLine,
    NightMatchColors.wrong,
    isDashed: true,
  ),
  ExclusiveRowKind.wrong || ExclusiveRowKind.unknown => const _RowLook(
    NightMatchColors.card,
    NightMatchColors.faintLine,
    NightMatchColors.wrong,
  ),
};

/// One row of the reveal: the name, who wrote it and what it scored. A row not yet reached is
/// dimmed.
class ExclusiveRowTile extends StatelessWidget {
  const ExclusiveRowTile({
    required this.kind,
    required this.name,
    required this.writers,
    required this.verdict,
    required this.isRevealed,
    super.key,
  });

  final ExclusiveRowKind kind;
  final String name;

  /// Who wrote it, `isMe` for the accent pill.
  final List<({String name, bool isMe})> writers;
  final String verdict;
  final bool isRevealed;

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(kind);
    final isDim = kind == ExclusiveRowKind.wrong;
    final content = Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: look.background,
        borderRadius: BorderRadius.circular(12),
        border: look.isDashed ? null : Border.all(color: look.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  name,
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    color: isDim
                        ? NightMatchColors.muted
                        : NightMatchColors.ink,
                    decoration: kind == ExclusiveRowKind.clash
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: NightMatchColors.wrong,
                    decorationThickness: 2,
                  ),
                ),
                for (final writer in writers) _WriterPill(writer: writer),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            verdict,
            style: context.matchText.label.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: look.verdict,
            ),
          ),
        ],
      ),
    );
    return AnimatedOpacity(
      opacity: isRevealed ? 1 : 0.35,
      duration: const Duration(milliseconds: 250),
      child: look.isDashed
          ? DashedBorder(color: look.border, child: content)
          : content,
    );
  }
}

class _WriterPill extends StatelessWidget {
  const _WriterPill({required this.writer});

  final ({String name, bool isMe}) writer;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: NightMatchColors.pitchNight,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      writer.name,
      style: context.matchText.caption.copyWith(
        fontSize: 11,
        height: 20 / 11,
        color: writer.isMe ? NightMatchColors.accent : NightMatchColors.muted,
      ),
    ),
  );
}
