import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/actions/reveal_actions.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The answer bar while I hold the buzz (artboard `BuzzerAnswering`): the keyboard opens with it,
/// because the answer window is a few seconds (`games-ux-pass.md` §2.6). The server's answer
/// window drives its timer; what I type is judged by the server only.
class BuzzerAnswerBar extends ConsumerWidget {
  const BuzzerAnswerBar({
    required this.round,
    required this.battle,
    this.isEnabled = true,
    super.key,
  });

  final RevealRound round;
  final BattleState battle;
  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final expectsNumber = round.answerKind?.expectsNumber ?? false;
    final windowMs = battle
        .publicConfig[round.isFinalWindow ? 'finalWindowMs' : 'answerWindowMs'];
    final actions = ref.read(battleSessionProvider.notifier).reveal;
    return AnswerBar(
      prompt: switch (round.answerKind?.code) {
        'PLAYER' => l10n.battleBuzzerPromptPlayer,
        'NUMBER' => l10n.battleBuzzerPromptNumber,
        _ => l10n.battleBuzzerPromptAny,
      },
      placeholder: l10n.battleBuzzerAnswerPlaceholder,
      sendLabel: l10n.battleBuzzerSend,
      deadline: round.answerDeadlineAt,
      totalTime: windowMs is num
          ? Duration(milliseconds: windowMs.toInt())
          : null,
      isEnabled: isEnabled,
      autofocus: true,
      onSubmitted: (text) {
        final number = num.tryParse(text.trim());
        if (expectsNumber && number != null) {
          actions.answerWithNumber(number);
        } else {
          actions.answerWithText(text);
        }
      },
    );
  }
}
