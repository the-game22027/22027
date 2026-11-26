/// The battle game types of the contract (`WEBSOCKET.md` §2); [GameType.unknown] for a type
/// this app does not know yet.
enum GameType {
  buzzer,
  career,
  whoIsPlayer,
  grid,
  mines,
  auction,
  vault,
  hex,
  lineup,
  oneTwo,
  bridge,
  thread,
  imposter,
  unknown,
}

GameType findGameTypeByCode(String code) => switch (code) {
  'BUZZER' => GameType.buzzer,
  'CAREER' => GameType.career,
  'WHO_IS_PLAYER' => GameType.whoIsPlayer,
  'GRID' => GameType.grid,
  'MINES' => GameType.mines,
  'AUCTION' => GameType.auction,
  'VAULT' => GameType.vault,
  'HEX' => GameType.hex,
  'LINEUP' => GameType.lineup,
  'ONE_TWO' => GameType.oneTwo,
  'BRIDGE' => GameType.bridge,
  'THREAD' => GameType.thread,
  'IMPOSTER' => GameType.imposter,
  _ => GameType.unknown,
};

String convertGameTypeToCode(GameType gameType) => switch (gameType) {
  GameType.buzzer => 'BUZZER',
  GameType.career => 'CAREER',
  GameType.whoIsPlayer => 'WHO_IS_PLAYER',
  GameType.grid => 'GRID',
  GameType.mines => 'MINES',
  GameType.auction => 'AUCTION',
  GameType.vault => 'VAULT',
  GameType.hex => 'HEX',
  GameType.lineup => 'LINEUP',
  GameType.oneTwo => 'ONE_TWO',
  GameType.bridge => 'BRIDGE',
  GameType.thread => 'THREAD',
  GameType.imposter => 'IMPOSTER',
  GameType.unknown => throw ArgumentError('unknown game type has no code'),
};
