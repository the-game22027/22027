import 'package:the_game/core/models/entity_ref.dart';

/// The artboard's board (`HexPlay`), row by row, in the viewer's language.
List<String> hexSampleLetters(bool isAr) => isAr
    ? const [
        'أ',
        'ت',
        'ج',
        'ح',
        'خ',
        'د',
        'ر',
        'ز',
        'س',
        'ف',
        'ب',
        'ك',
        'م',
        'ع',
        'ل',
        'ن',
        'ص',
        'ش',
        'غ',
        'ه',
        'و',
        'ي',
        'ث',
        'م',
        'س',
      ]
    : const [
        'A',
        'T',
        'G',
        'H',
        'K',
        'D',
        'R',
        'Z',
        'S',
        'F',
        'B',
        'C',
        'M',
        'O',
        'L',
        'N',
        'P',
        'S',
        'G',
        'H',
        'W',
        'Y',
        'T',
        'M',
        'S',
      ];

/// Mid-board (`HexMyPick`): you hold 6, 10, 11, 13; Karim holds 2, 7, 8, 17.
List<String?> hexMidOwners({Map<int, String> extra = const {}}) => [
  for (var cell = 0; cell < 25; cell++)
    extra[cell] ??
        (const {6, 10, 11, 13}.contains(cell)
            ? 'p-human'
            : const {2, 7, 8, 17}.contains(cell)
            ? 'p-bot'
            : null),
];

/// The owners of the three `HexResult` views.
List<String?> hexResultOwners(Set<int> mine, Set<int> theirs) => [
  for (var cell = 0; cell < 25; cell++)
    mine.contains(cell)
        ? 'p-human'
        : theirs.contains(cell)
        ? 'p-bot'
        : null,
];

String hexSampleQuestion(bool isAr) =>
    isAr ? 'لعبوا لليفربول في أوروبا' : 'Played for Liverpool in Europe';

EntityRef hexName(String ar, String en, bool isAr) =>
    EntityRef(entityId: en.toLowerCase(), name: isAr ? ar : en);

List<EntityRef> hexOtherNames(bool isAr) => [
  hexName('ماك أليستر', 'Mac Allister', isAr),
  hexName('ميلنر', 'Milner', isAr),
  hexName('ماتيب', 'Matip', isAr),
  hexName('مايكل أوين', 'Michael Owen', isAr),
];
