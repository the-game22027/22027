import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/buzzer_reveal.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

/// What stands for an answer (`games-ux-pass.md` §2.5): the crest or flag the server sent (cached,
/// with the short code while it loads or if it fails), a shield for a club without one, else the
/// initials of a player's name.
class BuzzerAnswerCrest extends StatelessWidget {
  const BuzzerAnswerCrest({
    required this.answer,
    this.answerKind,
    this.size = 48,
    super.key,
  });

  final RevealedAnswer? answer;

  /// The round's `answerKind`, when this phone saw the round start.
  final RoundAnswerKind? answerKind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = findInitialsOfName(answer?.label ?? '');
    final logoUrl = answer?.logoUrl;
    if (logoUrl != null) {
      return NetworkCrest(
        code: initials,
        imageUrl: logoUrl,
        size: size,
        codeColor: NightMatchColors.accent,
      );
    }
    if (answerKind?.code == 'CLUB') {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: NightMatchColors.raisedHigh,
          shape: BoxShape.circle,
        ),
        child: AppIcon(
          AppIcons.shield,
          size: size * 0.5,
          color: NightMatchColors.accent,
        ),
      );
    }
    return PlayerAvatar(initials: initials, size: size, isMe: true);
  }
}
