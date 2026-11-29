import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/worlds/studio_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/actions/reveal_actions.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_live_body.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_result_body.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// البازر (artboards on the buzzer page): clues appear one by one, the first to buzz answers.
/// Every state comes from the server's events; the app only sends the buzz and the answer.
class BuzzerScreen extends ConsumerWidget {
  const BuzzerScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moment = findBuzzerMoment(battle);
    final studioMode = switch (moment) {
      BuzzerAnswering() => StudioMode.buzz,
      BuzzerLockedOut() => StudioMode.wrong,
      BuzzerRevealing(:final rivalWrongAnswer?)
          when rivalWrongAnswer.participantId != '' =>
        StudioMode.wrong,
      BuzzerRoundOver(didIWin: true) => StudioMode.win,
      _ => StudioMode.play,
    };
    return BattleScaffold(
      world: StudioWorld(
        mode: studioMode,
        presence: moment is BuzzerAnswering
            ? WorldPresence.faint
            : WorldPresence.full,
      ),
      bar: BattleBarOfState(battle: battle),
      body: switch (moment) {
        BuzzerRoundOver() => BuzzerResultBody(battle: battle, moment: moment),
        BuzzerWaiting() => const SizedBox.shrink(),
        _ => BuzzerLiveBody(battle: battle, moment: moment),
      },
      answerBar: moment is BuzzerAnswering
          ? _BuzzerAnswerBar(round: moment.round, battle: battle)
          : null,
    );
  }
}

class _BuzzerAnswerBar extends ConsumerWidget {
  const _BuzzerAnswerBar({required this.round, required this.battle});

  final RevealRound round;
  final BattleState battle;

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
