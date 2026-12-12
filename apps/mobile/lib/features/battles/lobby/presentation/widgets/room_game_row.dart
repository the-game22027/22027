import 'package:flutter/material.dart';

import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_choice_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every game in one row that scrolls sideways: its logo and title, and a + that adds it.
class RoomGameRow extends StatelessWidget {
  const RoomGameRow({required this.isFull, required this.onAdd, super.key});

  final bool isFull;
  final ValueChanged<GameType> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RoomChoiceRow(
      cards: [
        for (final gameType in playableGameTypes)
          RoomChoiceCard(
            actionKey: Key('add-${convertGameTypeToCode(gameType)}'),
            // The game's animated scene fills the round mark (games UX pass §10.4).
            buildMark: (_) => SizedBox.square(
              dimension: RoomChoiceCard.markSize,
              child: RepaintBoundary(child: GameArt(gameType: gameType)),
            ),
            label: describeGameGuide(gameType, l10n).name,
            actionLabel: l10n.roomAddGameLabel(
              describeGameGuide(gameType, l10n).name,
            ),
            tag: switch (findGameSeats(gameType)) {
              GameSeats.threeOrMore => '3+',
              GameSeats.fourOrMore => '4+',
              _ => null,
            },
            accent: findGameAccentColor(gameType),
            onPressed: isFull ? null : () => onAdd(gameType),
          ),
      ],
    );
  }
}
