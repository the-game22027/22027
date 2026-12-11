import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_avatars.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_banter.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_continue.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_hold_scope.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The floating «نكمل» capsule between rounds (`08` §2.5).
class BattleHoldStrip extends StatelessWidget {
  const BattleHoldStrip({required this.battle, required this.hold, super.key});

  final BattleState battle;
  final BattleHold hold;

  @override
  Widget build(BuildContext context) {
    final bottomSafeArea = MediaQuery.paddingOf(context).bottom;
    return _BattleHoldStripEntrance(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          0,
          MatchSpacing.screenGutter,
          bottomSafeArea,
        ),
        child: SizedBox(
          height: BattleHoldStripMetrics.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.card,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
              border: Border.all(color: NightMatchColors.line),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MatchSpacing.small,
              ),
              child: Row(
                children: [
                  BattleHoldAvatars(battle: battle, hold: hold),
                  const SizedBox(width: MatchSpacing.small),
                  Expanded(
                    child: _HoldLines(battle: battle, hold: hold),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  BattleHoldContinueButton(battle: battle, hold: hold),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HoldLines extends StatelessWidget {
  const _HoldLines({required this.battle, required this.hold});

  final BattleState battle;
  final BattleHold hold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line =
        findBattleHoldCommentatorLine(l10n, battle, hold) ??
        l10n.battleHoldUpNext(hold.nextRoundNo);
    final waiting = _waitingLine(l10n);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          line,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.matchText.label,
        ),
        if (waiting != null)
          Text(
            waiting,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.caption,
          ),
      ],
    );
  }

  /// Shown only after this player tapped: one name when a single other player
  /// is still not ready, otherwise the general waiting line.
  String? _waitingLine(AppLocalizations l10n) {
    final iAmReady = hold.readyParticipantIds.contains(battle.youParticipantId);
    if (!iAmReady) return null;
    final stillWaiting = [
      for (final player in battle.players)
        if (_isStillWaiting(player)) player.displayName,
    ];
    if (stillWaiting.length == 1) {
      return l10n.battleHoldWaitingFor(stillWaiting.single);
    }
    return l10n.battleHoldWaiting;
  }

  bool _isStillWaiting(BattlePlayer player) =>
      !player.hasForfeited &&
      player.participantId != battle.youParticipantId &&
      !hold.readyParticipantIds.contains(player.participantId);
}

class _BattleHoldStripEntrance extends StatelessWidget {
  const _BattleHoldStripEntrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: BattleHoldStripMetrics.entrance,
      curve: Curves.easeOut,
      child: child,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * MatchSpacing.large),
          child: child,
        ),
      ),
    );
  }
}
