import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/reveal/data/parsers/reveal_parser.dart';
import 'package:the_game/features/battles/games/reveal/data/parsers/reveal_snapshot_reader.dart';

/// The reveal-and-buzz games for the engine (`08` §3.1): one round shape, three game types.
const buzzerModule = GameModule(
  gameType: GameType.buzzer,
  eventNames: {'round:clue', 'round:buzzed', 'round:wrong', 'round:resumed'},
  parseRoundStart: parseRevealRoundStart,
  parseEvent: parseRevealEvent,
  readSnapshotRound: readRevealSnapshotRound,
);

const whoIsPlayerModule = GameModule(
  gameType: GameType.whoIsPlayer,
  eventNames: {'round:clue', 'round:buzzed', 'round:wrong', 'round:resumed'},
  parseRoundStart: parseRevealRoundStart,
  parseEvent: parseRevealEvent,
  readSnapshotRound: readRevealSnapshotRound,
);

const careerModule = GameModule(
  gameType: GameType.career,
  eventNames: {'round:clue', 'round:buzzed', 'round:wrong', 'round:resumed'},
  parseRoundStart: parseRevealRoundStart,
  parseEvent: parseRevealEvent,
  readSnapshotRound: readRevealSnapshotRound,
);
