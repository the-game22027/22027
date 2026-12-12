import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_round_unit.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The games in the order they play, each with its rounds and a remove button.
class RoomSegmentList extends StatelessWidget {
  const RoomSegmentList({
    required this.segments,
    required this.onChangeRounds,
    required this.onRemove,
    super.key,
  });

  final List<RoomSegment> segments;
  final void Function(int index, int change) onChangeRounds;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final (index, segment) in segments.indexed)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: MatchSpacing.small,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.card,
                borderRadius: BorderRadius.circular(MatchRadius.large),
                border: Border.all(color: NightMatchColors.faintLine),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
                child: Row(
                  children: [
                    _GameThumbnail(gameType: segment.gameType),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            describeGameGuide(segment.gameType, l10n).name,
                            style: context.matchText.label.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            describeRoundUnit(segment.gameType, l10n),
                            style: context.matchText.caption.copyWith(
                              color: NightMatchColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Stepper(
                      rounds: segment.roundCount,
                      maxRounds: findRoundLimits(segment.gameType).maxRounds,
                      onChange: (change) => onChangeRounds(index, change),
                    ),
                    IconButton(
                      tooltip: l10n.roomRemoveGameLabel,
                      icon: const AppIcon(AppIcons.close, size: 18),
                      color: NightMatchColors.muted,
                      onPressed: segments.length > 1
                          ? () => onRemove(index)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The game's animated scene, small, where the row's number was (games UX pass §10.4): the
/// rows' order is the playing order.
class _GameThumbnail extends StatelessWidget {
  const _GameThumbnail({required this.gameType});

  final GameType gameType;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(MatchRadius.small),
    child: SizedBox.square(
      dimension: size,
      child: RepaintBoundary(child: GameArt(gameType: gameType)),
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.rounds,
    required this.maxRounds,
    required this.onChange,
  });

  final int rounds;
  final int maxRounds;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.roomRoundsLess,
            icon: const AppIcon(AppIcons.minus, size: 18),
            color: NightMatchColors.ink,
            disabledColor: NightMatchColors.disabled,
            onPressed: rounds > 1 ? () => onChange(-1) : null,
          ),
          SizedBox(
            width: 22,
            child: Text(
              '$rounds',
              textAlign: TextAlign.center,
              style: context.matchText.digits.copyWith(fontSize: 18),
            ),
          ),
          IconButton(
            tooltip: l10n.roomRoundsMore,
            icon: const AppIcon(AppIcons.plus, size: 18),
            color: NightMatchColors.ink,
            disabledColor: NightMatchColors.disabled,
            onPressed: rounds < maxRounds ? () => onChange(1) : null,
          ),
        ],
      ),
    );
  }
}
