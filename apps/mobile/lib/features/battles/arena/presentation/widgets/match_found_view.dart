import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/face_off.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segments_card.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The opponent is here (artboard `MatchFound`): who plays whom, the segments of the match, and
/// "جاهز" with the time left to say so before the server starts or cancels.
class MatchFoundView extends ConsumerStatefulWidget {
  const MatchFoundView({required this.battle, super.key});

  final BattleState battle;

  @override
  ConsumerState<MatchFoundView> createState() => _MatchFoundViewState();
}

class _MatchFoundViewState extends ConsumerState<MatchFoundView> {
  bool _isReady = false;

  Future<void> _markReady() async {
    setState(() => _isReady = true);
    await ref.read(battleSessionProvider.notifier).markReady();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deadline = widget.battle.readyDeadlineAt;
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
            child: Column(
              children: [
                const SizedBox(height: MatchSpacing.huge),
                Text(
                  widget.battle.isRoomBattle
                      ? l10n.battleRoomReadyTitle
                      : l10n.battleMatchFoundTitle,
                  style: context.matchText.headline,
                ),
                const SizedBox(height: MatchSpacing.huge),
                FaceOff(battle: widget.battle),
                const Spacer(),
                SegmentsCard(battle: widget.battle),
                const SizedBox(height: MatchSpacing.extraLarge),
                if (_isReady)
                  Text(
                    l10n.battleReadyWaiting,
                    style: context.matchText.caption.copyWith(fontSize: 14),
                  )
                else
                  ServerClockTicker(
                    builder: (context, serverNow) => AccentButton(
                      key: const Key('battle-ready'),
                      label: deadline == null
                          ? l10n.battleReadyButton
                          : '${l10n.battleReadyButton}  ${formatClock(countSecondsLeft(deadline, serverNow))}',
                      onPressed: _markReady,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
