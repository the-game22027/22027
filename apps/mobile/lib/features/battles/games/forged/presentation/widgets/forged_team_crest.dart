import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

/// A club's crest on a card, with its first letters while the image loads or when it has none.
class ForgedTeamCrest extends StatelessWidget {
  const ForgedTeamCrest({
    required this.card,
    required this.team,
    required this.size,
    super.key,
  });

  final ForgedCard card;
  final ForgedTeam team;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = team == ForgedTeam.home ? card.home.name : card.away.name;
    return NetworkCrest(
      code: name.characters.take(2).toString(),
      imageUrl: card.logoUrlOf(team),
      size: size,
    );
  }
}
