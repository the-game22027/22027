/// What kind of answer each round wanted, kept for its result: `round:result` does not repeat the
/// `answerKind` of `round:start`, and the result draws a club's shield from it. Kept in the route,
/// so a game screen rebuilt when the «نكمل» hold opens still knows it.
library;

import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/route_memory.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

void rememberAnswerKindOfRound(
  BuildContext context,
  String battleId,
  RevealRound round,
) {
  final kind = round.answerKind;
  if (kind == null) return;
  rememberInRoute(context, _findKeyOfRound(battleId, round.roundNo), kind.code);
}

RoundAnswerKind? recallAnswerKindOfRound(
  BuildContext context,
  String battleId,
  int roundNo,
) {
  final code = recallFromRoute(context, _findKeyOfRound(battleId, roundNo));
  return code is String ? RoundAnswerKind(code) : null;
}

String _findKeyOfRound(String battleId, int roundNo) =>
    'buzzer-answer-kind:$battleId:$roundNo';
