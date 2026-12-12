import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/route_memory.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_result_code.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Round-over view for الخزنة (`VaultOpened.dc.html`, games UX pass §12.1): the headline pops
/// like a stamp, the code's digits pop in one after another, then every question with its
/// answer. The points fly to the score on their own and the «نكمل» strip opens the next round,
/// so neither is repeated here. Its haptic and entrance play once per result.
class VaultResultView extends StatefulWidget {
  const VaultResultView({
    required this.battle,
    required this.result,
    required this.questions,
    super.key,
  });

  final BattleState battle;
  final RoundEnded result;
  final List<String> questions;

  @override
  State<VaultResultView> createState() => _VaultResultViewState();
}

class _VaultResultViewState extends State<VaultResultView> {
  bool _isFirstShow = false;

  String? get _openedBy => widget.result.reveal['openedBy'] as String?;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final key =
        'vault-result:${widget.battle.battleId}:${widget.result.roundNo}';
    if (!claimFirstShowOfMoment(context, key)) return;
    _isFirstShow = true;
    final openedBy = _openedBy;
    if (openedBy == widget.battle.youParticipantId) {
      playYesHaptic();
    } else if (openedBy != null) {
      playNoHaptic();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = _readCode(widget.result.reveal);
    final openedBy = _openedBy;
    final winnerName = openedBy == null
        ? null
        : widget.battle.findPlayer(openedBy)?.displayName;
    final (headline, accent) = openedBy == widget.battle.youParticipantId
        ? (l10n.vaultOpenedByYouTitle, NightMatchColors.accent)
        : winnerName != null
        ? (l10n.vaultOpenedByRivalTitle(winnerName), NightMatchColors.rival)
        : (l10n.vaultNobodyOpenedTitle, NightMatchColors.muted);
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        MatchSpacing.large,
        MatchSpacing.extraLarge,
        MatchSpacing.bottomSafeGap + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        PopIn(
          isAnimated: _isFirstShow,
          fromScale: 0.5,
          overshootScale: 1.12,
          duration: const Duration(milliseconds: 420),
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: context.matchText.headlineLarge.copyWith(
              fontSize: 42,
              color: accent,
            ),
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        VaultResultCode(code: code, accent: accent, isAnimated: _isFirstShow),
        const SizedBox(height: MatchSpacing.extraLarge),
        VaultResultAnswers(
          code: code,
          questions: widget.questions,
          isAnimated: _isFirstShow,
        ),
      ],
    );
  }
}

List<int> _readCode(Map<String, Object?> reveal) {
  final raw = reveal['code'];
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is num) item.toInt(),
  ];
}
