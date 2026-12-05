import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/game_stage.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_hook.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_parts.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One game on the play home (artboard `PlayHomeNext`): its stage (backdrop, wordmark, name), how
/// many play it and one line. Tapping the card customizes the game, the (i) shows how it plays.
class GameCard extends StatelessWidget {
  const GameCard({
    required this.gameType,
    required this.onOpen,
    required this.onShowHowToPlay,
    super.key,
  });

  final GameType gameType;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;

  static const height = 200.0;
  static const _stageHeight = 146.0;
  static const _controlsHeight = 34.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(gameType, l10n);
    return Semantics(
      container: true,
      child: SizedBox(
        height: height,
        child: Material(
          color: NightMatchColors.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: NightMatchColors.faintLine),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: InkWell(
                  onTap: onOpen,
                  child: Semantics(
                    button: true,
                    label: l10n.playCardOpenLabel(guide.name),
                    excludeSemantics: true,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                height: _stageHeight,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: GameStage(
                      gameType: gameType,
                      name: guide.name,
                      topInset: _controlsHeight,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: IgnorePointer(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: GameCardSeatsPill(
                      label: describeGameSeats(findGameSeats(gameType), l10n),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 4,
                end: 4,
                child: GameCardHowToPlayButton(
                  label: l10n.playCardHowToPlayLabel(guide.name),
                  onPressed: onShowHowToPlay,
                ),
              ),
              PositionedDirectional(
                start: 12,
                end: 12,
                top: _stageHeight + 8,
                child: IgnorePointer(
                  child: Text(
                    describeGameCardHook(gameType, l10n),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: context.matchText.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
