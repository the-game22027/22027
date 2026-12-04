import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

final whoHoldsNow = DateTime.utc(2026, 12, 4, 12, 0, 0);

List<WhoHoldsCondition> sampleConditions({required bool isArabic}) => [
  WhoHoldsCondition(
    id: 'club:juventus',
    kind: 'club',
    label: isArabic ? 'لعب في يوفنتوس' : 'Played for Juventus',
  ),
  WhoHoldsCondition(
    id: 'honour:ballon-dor',
    kind: 'honour',
    label: isArabic ? 'كسب الكرة الذهبية' : 'Won Ballon d\'Or',
  ),
];

List<WhoHoldsTile> makeTiles(List<Object> values, {Set<int> open = const {}}) =>
    [
      for (var i = 0; i < 7; i++)
        WhoHoldsTile(
          axis: defaultWhoHoldsAxes[i],
          isOpen: open.contains(i),
          value: values[i] is int
              ? WhoHoldsTileValue(number: values[i] as int)
              : WhoHoldsTileValue(label: values[i] as String),
        ),
    ];

WhoHoldsMyCard sampleMyCard({
  required bool isArabic,
  bool isPlaced = true,
  Set<int> open = const {0, 2},
}) {
  final conds = sampleConditions(isArabic: isArabic);
  final vals = isArabic
      ? <Object>['فرنسا', 'وسط', 1972, 1, 'بطل', 1, 'الذهبية']
      : <Object>['France', 'MID', 1972, 1, 'Champ', 1, 'Ballon'];
  final tiles = makeTiles(vals, open: open);
  return WhoHoldsMyCard(
    cardNo: isPlaced ? 1 : null,
    entityName: isArabic ? 'زيدان' : 'Zidane',
    facts: tiles.take(6).toList(),
    conditions: conds,
    shown: isPlaced ? conds[0] : null,
    hidden: isPlaced ? conds[1] : null,
    tiles: isPlaced ? tiles : const [],
  );
}

Map<String, WhoHoldsCard> sampleRivalCards({required bool isArabic}) => {
  'karim': WhoHoldsCard(
    participantId: 'karim',
    cardNo: 2,
    shown: WhoHoldsCondition(
      id: 'club:chelsea',
      kind: 'club',
      label: isArabic ? 'لعب في تشيلسي' : 'Played for Chelsea',
    ),
    tiles: makeTiles(
      isArabic
          ? ['كوت ديفوار', 'مهاجم', 1978, 1, 'شارك', 0, 'الأبطال']
          : ['Ivory Coast', 'FWD', 1978, 1, 'Played', 0, 'UCL'],
      open: {1, 2},
    ),
  ),
  'mariam': WhoHoldsCard(
    participantId: 'mariam',
    cardNo: 3,
    shown: WhoHoldsCondition(
      id: 'club:barcelona',
      kind: 'club',
      label: isArabic ? 'لعب في برشلونة' : 'Played for Barcelona',
    ),
    tiles: makeTiles(
      isArabic
          ? ['إسبانيا', 'وسط', 1984, 4, 'بطل', 0, 'المونديال']
          : ['Spain', 'MID', 1984, 4, 'Champ', 0, 'WC'],
      open: {3},
    ),
  ),
  'youssef': WhoHoldsCard(
    participantId: 'youssef',
    cardNo: 4,
    shown: WhoHoldsCondition(
      id: 'club:milan',
      kind: 'club',
      label: isArabic ? 'لعب في ميلان' : 'Played for Milan',
    ),
    tiles: makeTiles(
      isArabic
          ? ['البرازيل', 'وسط', 1982, 1, 'بطل', 1, 'الذهبية']
          : ['Brazil', 'MID', 1982, 1, 'Champ', 1, 'Ballon'],
    ),
  ),
};

WhoHoldsEndSummary sampleEndSummary({required bool isArabic}) =>
    WhoHoldsEndSummary(
      endReason: 'HOST_ENDED',
      cards: const [],
      players: const [
        WhoHoldsPlayerSummary(
          participantId: 'me',
          stars: 2,
          points: 7,
          named: 11,
          survived: 1,
        ),
        WhoHoldsPlayerSummary(
          participantId: 'mariam',
          stars: 1,
          points: 9,
          named: 8,
          survived: 0,
        ),
        WhoHoldsPlayerSummary(
          participantId: 'youssef',
          stars: 1,
          points: 2,
          named: 6,
          survived: 2,
        ),
        WhoHoldsPlayerSummary(
          participantId: 'karim',
          stars: 0,
          points: 4,
          named: 4,
          survived: 1,
        ),
      ],
      fastestCatch: WhoHoldsFastestCatch(
        guesserId: 'mariam',
        participantId: 'me',
        entityName: isArabic ? 'زيدان' : 'Zidane',
        openTiles: 1,
      ),
    );

BattleCompleted sampleCompletion() => BattleCompleted(
  serverTime: whoHoldsNow,
  battleId: 'b-wh-1',
  seq: 20,
  endReason: 'HOST_ENDED',
  yourOutcome: BattleOutcome.win,
  yourPlacement: 1,
  arePointsPending: false,
  placements: const [
    ParticipantPlacement(participantId: 'me', placement: 1, score: 2),
    ParticipantPlacement(participantId: 'mariam', placement: 2, score: 1),
    ParticipantPlacement(participantId: 'youssef', placement: 2, score: 1),
    ParticipantPlacement(participantId: 'karim', placement: 4, score: 0),
  ],
);
