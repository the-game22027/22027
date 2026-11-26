import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/game_module.dart';
import 'package:the_game/features/battles/games/vault/data/parsers/vault_parser.dart';
import 'package:the_game/features/battles/games/vault/data/parsers/vault_snapshot_reader.dart';

/// `VAULT` for the engine (`08 §12`).
const vaultModule = GameModule(
  gameType: GameType.vault,
  eventNames: {'vault:tried', 'vault:leak'},
  parseRoundStart: parseVaultRoundStart,
  parseEvent: parseVaultEvent,
  readSnapshotRound: readVaultSnapshotRound,
);
