import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/face_off.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_header.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/segments_card.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The opponent is here: who plays whom, the games of the match, and "جاهز"
/// before the server starts or cancels. The list scrolls on a short phone;
/// the button stays pinned.
class MatchFoundView extends ConsumerStatefulWidget {
  const MatchFoundView({required this.battle, super.key});

  final BattleState battle;

  @override
  ConsumerState<MatchFoundView> createState() => _MatchFoundViewState();
}

class _MatchFoundViewState extends ConsumerState<MatchFoundView> {
  bool _isReady = false;

  Future<void> _markReady() async {
    if (_isReady) return;
    setState(() => _isReady = true);
    await ref.read(battleSessionProvider.notifier).markReady();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: PitchWorld(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Centred in the room above «جاهز», so no empty band opens under the
                // programme; it still scrolls on a short phone.
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              MatchFoundHeader(
                                isRoomBattle: widget.battle.isRoomBattle,
                              ),
                              const SizedBox(height: MatchSpacing.extraLarge),
                              FaceOff(
                                battle: widget.battle,
                                isMySideReady: _isReady,
                              ),
                              const SizedBox(height: MatchSpacing.extraLarge),
                              SegmentsCard(battle: widget.battle),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: MatchSpacing.large),
                _ReadyAction(
                  isReady: _isReady,
                  deadline: widget.battle.readyDeadlineAt,
                  waitingLabel: l10n.battleReadyWaiting,
                  readyLabel: l10n.battleReadyButton,
                  onReady: _markReady,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadyAction extends StatelessWidget {
  const _ReadyAction({
    required this.isReady,
    required this.deadline,
    required this.waitingLabel,
    required this.readyLabel,
    required this.onReady,
  });

  final bool isReady;
  final DateTime? deadline;
  final String waitingLabel;
  final String readyLabel;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    if (isReady) {
      return Text(
        waitingLabel,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(fontSize: 14),
      );
    }
    return ServerClockTicker(
      builder: (context, serverNow) => AccentButton(
        key: const Key('battle-ready'),
        label: deadline == null
            ? readyLabel
            : '$readyLabel  ${formatClock(countSecondsLeft(deadline!, serverNow))}',
        onPressed: onReady,
      ),
    );
  }
}
