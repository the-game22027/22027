import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';

/// What the server said about a forge (`WEBSOCKET.md` §3, `forged:forge`).
enum ForgedForgeOutcome {
  accepted,

  /// The captain's own starter slot: forge the armband instead (`HC` / `AC`).
  captainCannotBeSwapped,

  /// Not a player of that team in that match (or not on the bench for a starter).
  lieNotInMatch,
  lieIsTheTruth,

  /// A bench player of another line: a starter is replaced in his own line.
  wrongPosition,
  notForgeable,
  noToolLeft,

  /// Anything else (the window closed, no connection).
  refused,
}

/// The `FORGED` commands (`08` §26.3, `WEBSOCKET.md` §3). Accepted commands show at once on the
/// round: the server sends your own forge, lens and verdict back only in the ack.
class ForgedActions {
  const ForgedActions(this._sender);

  final RoundCommandSender _sender;

  /// `forged:forge`: a typed lie for [slotId] on the card going to your rival.
  Future<ForgedForgeOutcome> forgeName(String slotId, String text) =>
      _forgeWith(slotId, {'text': text});

  Future<ForgedForgeOutcome> _forgeWith(
    String slotId,
    Map<String, Object?> lie,
  ) async {
    final result = await _sender.sendRoundCommand('forged:forge', {
      'slotId': slotId,
      'lie': lie,
    });
    final round = _sender.currentRound;
    if (result case BattleCommandAccepted(
      :final ack,
    ) when round is ForgedRound) {
      final data = ack['data'];
      if (data is Map<Object?, Object?>) {
        final reader = JsonObjectReader(data, 'forged:forge ack');
        _sender.replaceCurrentRound(
          round.copyWith(
            myForge: ForgedMyForge.lie(
              slotId: reader.readString('slotId'),
              part: findForgedPartByCode(reader.readString('part')),
              lie: readEntityRef(reader.readObject('lie')),
            ),
          ),
        );
      }
    }
    return _readForgeOutcome(result);
  }

  /// `forged:forge` with a player picked on the card, by id, never typed: the bench player who
  /// comes on for a starter, or the starter who takes the captain's armband.
  Future<ForgedForgeOutcome> forgePlayer(String slotId, EntityRef player) =>
      _forgeWith(slotId, {'entityId': player.entityId});

  /// `forged:forge` for the score (slot `SC`): two whole numbers, the fake result of the match.
  Future<ForgedForgeOutcome> forgeScore(int home, int away) =>
      _forgeWith(forgedScoreSlotId, {
        'score': {'home': home, 'away': away},
      });

  /// `forged:forge { clean: true }` («سيبه نضيف»): the card goes to your rival unchanged.
  Future<ForgedForgeOutcome> sendCardClean() async {
    final result = await _sender.sendRoundCommand('forged:forge', {
      'clean': true,
    });
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted && round is ForgedRound) {
      _sender.replaceCurrentRound(
        round.copyWith(
          myForge: const ForgedMyForge.clean(),
          cleanBluffsLeft: (round.cleanBluffsLeft - 1).clamp(0, 99),
        ),
      );
    }
    return _readForgeOutcome(result);
  }

  /// `forged:lens` («العدسة»): which part of your card was forged, or that it is clean.
  Future<ForgedPart?> useLens() async {
    final result = await _sender.sendRoundCommand('forged:lens', {});
    final round = _sender.currentRound;
    if (result case BattleCommandAccepted(
      :final ack,
    ) when round is ForgedRound) {
      final data = ack['data'];
      final part = findForgedPartByCode(
        data is Map<Object?, Object?> ? data['part'] as String? : null,
      );
      _sender.replaceCurrentRound(
        round.copyWith(
          lens: part,
          lensesLeft: (round.lensesLeft - 1).clamp(0, 99),
        ),
      );
      return part;
    }
    return null;
  }

  /// `forged:accuse`: [slotId] is fake and [truth] is the real name. Judged only at the reveal.
  Future<BattleCommandResult> accuseName(String slotId, String truth) =>
      _sendVerdict(ForgedVerdictKind.accuse, 'forged:accuse', {
        'slotId': slotId,
        'truth': {'text': truth},
      });

  /// `forged:accuse` for the score: it is fake and the real result is [home] - [away].
  Future<BattleCommandResult> accuseScore(int home, int away) =>
      _sendVerdict(ForgedVerdictKind.accuse, 'forged:accuse', {
        'slotId': forgedScoreSlotId,
        'truth': {
          'score': {'home': home, 'away': away},
        },
      });

  /// `forged:clean`: the card forged for you is clean.
  Future<BattleCommandResult> callCardClean() =>
      _sendVerdict(ForgedVerdictKind.clean, 'forged:clean', {});

  Future<BattleCommandResult> _sendVerdict(
    ForgedVerdictKind kind,
    String event,
    Map<String, Object?> fields,
  ) async {
    final result = await _sender.sendRoundCommand(event, fields);
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted && round is ForgedRound) {
      _sender.replaceCurrentRound(round.copyWith(myVerdict: kind));
    }
    return result;
  }

  ForgedForgeOutcome _readForgeOutcome(BattleCommandResult result) =>
      switch (result) {
        BattleCommandAccepted() => ForgedForgeOutcome.accepted,
        BattleCommandRejected(:final code) => switch (code) {
          'CAPTAIN_CANNOT_BE_SWAPPED' =>
            ForgedForgeOutcome.captainCannotBeSwapped,
          'LIE_NOT_IN_MATCH' => ForgedForgeOutcome.lieNotInMatch,
          'LIE_IS_THE_TRUTH' => ForgedForgeOutcome.lieIsTheTruth,
          'WRONG_POSITION' => ForgedForgeOutcome.wrongPosition,
          'NOT_FORGEABLE' => ForgedForgeOutcome.notForgeable,
          'NO_TOOL_LEFT' => ForgedForgeOutcome.noToolLeft,
          _ => ForgedForgeOutcome.refused,
        },
      };
}

/// `session.forged.…`: the game's commands on the battles session (ADR-0028).
extension ForgedActionsOfSession on BattleSessionViewModel {
  ForgedActions get forged => ForgedActions(this);
}
