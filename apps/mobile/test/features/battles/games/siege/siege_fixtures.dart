/// Sample `SIEGE` payloads matching `WEBSOCKET.md` §4.3 & §8e.
library;

Map<String, Object?> siegeBoardJson({int size = 3}) => {
  'size': size,
  'cells': [
    for (var i = 0; i < size * size; i++)
      {
        'club': {'id': 'club-$i', 'name': 'Club $i'},
        'kind': i == 0 ? 'LEAGUE_GOALS' : 'BALLON_DOR',
        'title': 'Cell $i title',
        if (i == 0) 'threshold': 100,
      },
  ],
};

Map<String, Object?> siegeRoundStartJson({int size = 3}) => {
  'roundNo': 1,
  'gameType': 'SIEGE',
  'board': siegeBoardJson(size: size),
  'positions': {
    'p-human': {'row': size - 1, 'col': size - 1},
    'p-bot': {'row': 0, 'col': 0},
  },
  'firstMoverId': 'p-human',
};

Map<String, Object?> siegeTurnJson({
  int turnNo = 1,
  String participantId = 'p-human',
  String deadline = '2026-12-05T12:00:20.000Z',
  List<Map<String, Object?>> reachable = const [
    {'row': 1, 'col': 2},
    {'row': 2, 'col': 1},
  ],
}) => {
  'roundNo': 1,
  'turnNo': turnNo,
  'participantId': participantId,
  'turnDeadlineAt': deadline,
  'reachable': reachable,
};
