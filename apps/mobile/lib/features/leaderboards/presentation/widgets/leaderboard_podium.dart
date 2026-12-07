import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_formats.dart';

/// The first three of the board on a podium: the leader in the middle, taller, second at the
/// start side and third at the end side. Fewer than three players leave their slots empty.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({required this.rows, super.key});

  /// The first rows of the board, best first; only the first three are drawn.
  final List<LeaderboardRow> rows;

  @override
  Widget build(BuildContext context) {
    LeaderboardRow? at(int index) => index < rows.length ? rows[index] : null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _Slot(row: at(1), place: 2)),
        const SizedBox(width: MatchSpacing.small),
        Expanded(child: _Slot(row: at(0), place: 1)),
        const SizedBox(width: MatchSpacing.small),
        Expanded(child: _Slot(row: at(2), place: 3)),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.row, required this.place});

  final LeaderboardRow? row;
  final int place;

  bool get _isFirst => place == 1;

  double get _pedestalHeight => switch (place) {
    1 => 78.0,
    2 => 56.0,
    _ => 42.0,
  };

  @override
  Widget build(BuildContext context) {
    final row = this.row;
    final accent = _isFirst ? NightMatchColors.accent : NightMatchColors.muted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (row != null) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: _isFirst ? 1 : 0.6),
                width: _isFirst ? 2.5 : 1.5,
              ),
              boxShadow: _isFirst
                  ? [
                      BoxShadow(
                        color: NightMatchColors.accent.withValues(alpha: 0.3),
                        blurRadius: 22,
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: PlayerAvatar(
                initials: findLeaderboardInitial(row.user.displayName),
                avatarUrl: row.user.avatarUrl,
                size: _isFirst ? 68 : 54,
                isMe: row.isMe,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            row.user.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(
              fontSize: 13,
              color: row.isMe ? NightMatchColors.accent : NightMatchColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatLeaderboardPoints(row.points),
            textDirection: TextDirection.ltr,
            style: context.matchText.digits.copyWith(
              fontSize: _isFirst ? 20 : 16,
              color: accent,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: _pedestalHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            border: Border.all(color: NightMatchColors.faintLine),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: _isFirst ? 0.22 : 0.10),
                NightMatchColors.card.withValues(alpha: 0),
              ],
            ),
          ),
          child: Text(
            '${row?.rank ?? place}',
            style: context.matchText.digits.copyWith(
              fontSize: 30,
              color: accent.withValues(alpha: 0.55),
            ),
          ),
        ),
      ],
    );
  }
}
