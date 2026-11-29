import 'package:flutter/material.dart';

import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_choice_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every game as a square with its logo and name, four to a row; a tap adds it to the room.
class RoomGameGrid extends StatelessWidget {
  const RoomGameGrid({required this.isFull, required this.onAdd, super.key});

  final bool isFull;
  final ValueChanged<GameType> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: MatchSpacing.small,
      crossAxisSpacing: MatchSpacing.small,
      childAspectRatio: 0.92,
      children: [
        for (final gameType in playableGameTypes)
          RoomChoiceTile(
            label: describeGameGuide(gameType, l10n).name,
            tag: findGameSeats(gameType) == GameSeats.fourOrMore ? '4+' : null,
            accent: findGameAccentColor(gameType),
            leading: _GameLogo(gameType: gameType),
            isEnabled: !isFull,
            onTap: () => onAdd(gameType),
          ),
      ],
    );
  }
}

class _GameLogo extends StatelessWidget {
  const _GameLogo({required this.gameType});

  final GameType gameType;

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Icon(findGameIcon(gameType), color: accent, size: 20),
    );
  }
}
