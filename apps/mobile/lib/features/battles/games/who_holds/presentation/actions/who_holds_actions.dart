import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';

/// Structured pick result for `MeenPick` (accepted or one of the 5 server refusals).
class WhoHoldsPickResult {
  const WhoHoldsPickResult({
    required this.accepted,
    this.refusalCode,
    this.missingConditions = const [],
    this.typedText = '',
  });

  final bool accepted;
  final String? refusalCode;
  final List<int> missingConditions;
  final String typedText;
}

/// Structured guess result (`RIGHT`, `WRONG`, `UNKNOWN`, or rejected code + lockout).
class WhoHoldsGuessResult {
  const WhoHoldsGuessResult({
    required this.accepted,
    this.verdict,
    this.refusalCode,
    this.lockedUntil,
  });

  final bool accepted;
  final String? verdict;
  final String? refusalCode;
  final DateTime? lockedUntil;
}

/// The four `WHO_HOLDS` commands (`WEBSOCKET.md` §3).
class WhoHoldsActions {
  const WhoHoldsActions(this._sender);

  final RoundCommandSender _sender;

  /// `whoHolds:pick`: picks your hidden player; stores private card facts on accept.
  Future<WhoHoldsPickResult> pickCard(String text) async {
    final result = await _sender.sendRoundCommand('whoHolds:pick', {
      'answer': {'text': text},
    });
    if (result is BattleCommandRejected) {
      final rawMissing = result.data['conditions'];
      final missing = rawMissing is List
          ? [
              for (final item in rawMissing)
                if (item is num) item.toInt(),
            ]
          : const <int>[];
      return WhoHoldsPickResult(
        accepted: false,
        refusalCode: result.code,
        missingConditions: missing,
        typedText: text,
      );
    }
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted && round is WhoHoldsRound) {
      if (result.ack['data'] case final Map<Object?, Object?> data) {
        final reader = JsonObjectReader(data, 'whoHolds:pick ack');
        final cardObj = reader.readOptionalObject('card');
        final deadline = reader.readOptionalTimestamp('chooseDeadlineAt');
        if (cardObj != null) {
          final myCard = _readPickAckCard(cardObj);
          final you = _sender.youParticipantId;
          _sender.replaceCurrentRound(
            round.copyWith(
              myCard: myCard,
              chooseDeadlineAt: deadline,
              seats: {
                ...round.seats,
                you: round
                    .seatOf(you)
                    .copyWith(state: WhoHoldsSeatState.choosing),
              },
            ),
          );
        }
      }
    }
    return WhoHoldsPickResult(accepted: true, typedText: text);
  }

  /// `whoHolds:show`: chooses which of the two conditions (`0` or `1`) is shown.
  Future<BattleCommandResult> showCondition(int condition) =>
      _sender.sendRoundCommand('whoHolds:show', {'condition': condition});

  /// `whoHolds:guess`: names a rival's card; updates `lockedUntil` immediately on wrong guess.
  Future<WhoHoldsGuessResult> guessCard({
    required String targetId,
    required int cardNo,
    required String text,
  }) async {
    final result = await _sender.sendRoundCommand('whoHolds:guess', {
      'targetId': targetId,
      'cardNo': cardNo,
      'answer': {'text': text},
    });
    if (result is BattleCommandRejected) {
      final lockedStr = result.data['lockedUntil'];
      final locked = lockedStr is String
          ? DateTime.tryParse(lockedStr)?.toUtc()
          : null;
      _setLockedUntil(locked);
      return WhoHoldsGuessResult(
        accepted: false,
        refusalCode: result.code,
        lockedUntil: locked,
      );
    }
    if (result is BattleCommandAccepted) {
      if (result.ack['data'] case final Map<Object?, Object?> data) {
        final reader = JsonObjectReader(data, 'whoHolds:guess ack');
        final locked = reader.readOptionalTimestamp('lockedUntil');
        if (locked != null) _setLockedUntil(locked);
        return WhoHoldsGuessResult(
          accepted: true,
          verdict: reader.readOptionalString('result'),
          lockedUntil: locked,
        );
      }
    }
    return const WhoHoldsGuessResult(accepted: true);
  }

  /// `whoHolds:end`: room host closes the match early.
  Future<BattleCommandResult> endMatch() =>
      _sender.sendRoundCommand('whoHolds:end', {});

  /// Clears the local star celebration banner after the player taps «كمّل».
  void dismissStarMoment() {
    final round = _sender.currentRound;
    if (round is WhoHoldsRound && round.starMoment != null) {
      _sender.replaceCurrentRound(round.copyWith(starMoment: null));
    }
  }

  void _setLockedUntil(DateTime? lockedUntil) {
    if (lockedUntil == null) return;
    final round = _sender.currentRound;
    if (round is WhoHoldsRound) {
      _sender.replaceCurrentRound(round.copyWith(lockedUntil: lockedUntil));
    }
  }

  WhoHoldsMyCard _readPickAckCard(JsonObjectReader card) => WhoHoldsMyCard(
    cardNo: card.readOptionalInt('cardNo'),
    entityName: card.readObject('entity').readString('name'),
    facts: [
      if (card.json.containsKey('facts'))
        for (final fact in card.readObjectList('facts'))
          WhoHoldsTile(
            axis: findWhoHoldsAxisByCode(fact.readString('axis')),
            isOpen: false,
            value: WhoHoldsTileValue(
              label: fact.readObject('value').readOptionalString('label'),
              number: fact.readObject('value').readOptionalInt('number'),
            ),
          ),
    ],
    conditions: [
      if (card.json.containsKey('conditions'))
        for (final cond in card.readObjectList('conditions'))
          readWhoHoldsCondition(cond),
    ],
  );
}

extension WhoHoldsActionsOfSession on BattleSessionViewModel {
  WhoHoldsActions get whoHolds => WhoHoldsActions(this);
}
