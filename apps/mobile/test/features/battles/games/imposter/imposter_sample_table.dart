import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

/// The artboard's table (`ImposterPlay`): you, كريم, مريم, يوسف and نور.
List<BattlePlayer> imposterSamplePlayers(bool isAr) => [
  for (final (index, (id, ar, en)) in const [
    ('p-me', 'أنت', 'You'),
    ('p-karim', 'كريم', 'Karim'),
    ('p-mariam', 'مريم', 'Mariam'),
    ('p-youssef', 'يوسف', 'Youssef'),
    ('p-nour', 'نور', 'Nour'),
  ].indexed)
    BattlePlayer(
      participantId: id,
      kind: BattlePlayerKind.human,
      seat: index + 1,
      displayName: isAr ? ar : en,
    ),
];

/// The clue order of the round: مريم, you, يوسف, نور, كريم.
const imposterSampleOrder = [
  'p-mariam',
  'p-me',
  'p-youssef',
  'p-nour',
  'p-karim',
];

EntityRef imposterSampleSecret(bool isAr) =>
    EntityRef(entityId: 'salah', name: isAr ? 'محمد صلاح' : 'Mohamed Salah');

/// The first [count] clues of the artboard's round (يوسف is the imposter).
List<ImposterClue> imposterSampleClues(bool isAr, int count) {
  final ar = {
    'p-mariam': ['مصري', 'رقم 11'],
    'p-me': ['الدوري الإنجليزي', 'شمال قدمه'],
    'p-youssef': ['جناح سريع', 'جاب جول في نهائي'],
    'p-nour': ['ليفربول', 'لعب في روما قبلها'],
    'p-karim': ['الملك المصري', 'الحذاء الذهبي'],
  };
  final en = {
    'p-mariam': ['Egyptian', 'Number 11'],
    'p-me': ['Premier League', 'Left-footed'],
    'p-youssef': ['A fast winger', 'Scored in a final'],
    'p-nour': ['Liverpool', 'Played in Rome before'],
    'p-karim': ['The Egyptian King', 'Golden Boot'],
  };
  return [
    for (var turn = 0; turn < count; turn++)
      ImposterClue(
        participantId: imposterSampleOrder[turn % 5],
        clueRound: turn ~/ 5 + 1,
        text: (isAr ? ar : en)[imposterSampleOrder[turn % 5]]![turn ~/ 5],
      ),
  ];
}
