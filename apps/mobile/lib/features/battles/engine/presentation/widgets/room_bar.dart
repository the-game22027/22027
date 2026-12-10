import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_side.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar_seat.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

export 'package:the_game/features/battles/engine/presentation/widgets/room_bar_seat.dart'
    show RoomBarSeat;

/// Top of a room battle screen (`RoomBar.dc.html`): optional exit button, game + round, room code,
/// and every player in a horizontal strip (me first in accent).
class RoomBar extends StatelessWidget {
  const RoomBar({
    required this.gameName,
    required this.roundLabel,
    required this.seats,
    this.roomCode,
    this.onExit,
    super.key,
  });

  final String gameName;
  final String roundLabel;
  final List<RoomBarSeat> seats;
  final String? roomCode;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.large,
      FloodlightSafeArea.topPaddingOf(context),
      MatchSpacing.large,
      MatchSpacing.tiny,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (onExit != null) ...[
              BattleBarExitButton(onPressed: onExit!),
              const SizedBox(width: MatchSpacing.small),
            ],
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: gameName,
                  children: [
                    TextSpan(
                      text: ' · $roundLabel',
                      style: context.matchText.caption.copyWith(fontSize: 13),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.label.copyWith(fontSize: 13),
              ),
            ),
            if (roomCode != null) ...[
              const SizedBox(width: MatchSpacing.small),
              Text.rich(
                TextSpan(
                  text: '${AppLocalizations.of(context).exclusiveRoomWord} ',
                  children: [
                    TextSpan(
                      text: roomCode,
                      style: context.matchText.digits.copyWith(
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                style: context.matchText.caption.copyWith(fontSize: 11),
              ),
            ],
          ],
        ),
        const SizedBox(height: MatchSpacing.small),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (final seat in seats) RoomBarSeatView(seat: seat)],
        ),
      ],
    ),
  );
}
