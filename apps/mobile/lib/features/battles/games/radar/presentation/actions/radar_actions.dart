import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_readers.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';

/// What the server said about a typed guess (`WEBSOCKET.md` §3, `radar:guess`).
enum RadarGuessOutcome {
  /// A reading follows as `radar:read`.
  read,

  /// The hidden player: `round:result` follows.
  found,

  /// A player we have no full profile for: nothing is spent (`08` §22.1).
  notInRecords,
  unknownPlayer,
  alreadyGuessed,

  /// Anything else (the round closed, no guesses left, no connection).
  refused,
}

/// The `RADAR` commands (`08` §22.3, `WEBSOCKET.md` §3).
class RadarActions {
  const RadarActions(this._sender);

  final RoundCommandSender _sender;

  /// `radar:hide`: hides card [cardIndex] (0..2) of your own deal. An accepted hide shows as yours
  /// at once, since `radar:hidden` may arrive after the ack.
  Future<BattleCommandResult> hideCard(int cardIndex) async {
    final result = await _sender.sendRoundCommand('radar:hide', {
      'card': cardIndex,
    });
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted &&
        round is RadarRound &&
        cardIndex >= 0 &&
        cardIndex < round.cards.length) {
      _sender.replaceCurrentRound(
        round.copyWith(
          hidden: round.cards[cardIndex],
          hiddenBy: {...round.hiddenBy, _sender.youParticipantId},
        ),
      );
    }
    return result;
  }

  /// `radar:guess`: a typed player name, judged by the server only.
  Future<RadarGuessOutcome> guessPlayer(String text) async {
    final result = await _sender.sendRoundCommand('radar:guess', {
      'answer': {'text': text},
    });
    return switch (result) {
      BattleCommandAccepted(:final ack) => switch (_readResult(ack)) {
        'FOUND' => RadarGuessOutcome.found,
        'NOT_IN_RECORDS' => RadarGuessOutcome.notInRecords,
        _ => RadarGuessOutcome.read,
      },
      BattleCommandRejected(:final code) => switch (code) {
        'UNKNOWN_PLAYER' => RadarGuessOutcome.unknownPlayer,
        'ALREADY_GUESSED' => RadarGuessOutcome.alreadyGuessed,
        _ => RadarGuessOutcome.refused,
      },
    };
  }

  /// `radar:scout` («الكشّاف»): one tile of your hunted player, exact. The ack carries it only to
  /// you, so it is kept on the round here.
  Future<BattleCommandResult> useScout() async {
    final result = await _sender.sendRoundCommand('radar:scout', {});
    final round = _sender.currentRound;
    if (result is! BattleCommandAccepted || round is! RadarRound) return result;
    if (result.ack['data'] case final Map<Object?, Object?> data) {
      final reader = JsonObjectReader(data, 'radar:scout ack');
      _sender.replaceCurrentRound(
        round.copyWith(
          scoutsLeft: (round.scoutsLeft - 1).clamp(0, round.scoutsLeft),
          scout: RadarScout(
            axis: findRadarAxisByCode(reader.readString('axis')),
            value: readRadarValue(reader.readObject('value')),
          ),
        ),
      );
    }
    return result;
  }

  String? _readResult(Map<String, Object?> ack) {
    final data = ack['data'];
    return data is Map<Object?, Object?> ? data['result'] as String? : null;
  }
}

/// `session.radar.…`: the game's commands on the battles session (ADR-0028).
extension RadarActionsOfSession on BattleSessionViewModel {
  RadarActions get radar => RadarActions(this);
}
