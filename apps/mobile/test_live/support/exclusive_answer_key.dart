/// The answers of the `EXCLUSIVE` lists, read from the dev bundle on disk.
///
/// Unlike the other live checks, this one cannot play blind: a «قريتك» that hits and burns an
/// exclusive needs names that are really in the list, and a clash needs two players to write the
/// same real name. So the test reads the bundle the server imported (`dev-0017`) and looks the
/// round's three lists up by their titles. The server still judges everything; this only decides
/// what to type.
library;

import 'dart:convert';
import 'dart:io';

/// Where `questions:import` was run from, relative to `apps/mobile` (the test's working folder).
const liveExclusiveBundlePath = '../../data/bundles/dev-0017';

class ExclusiveAnswerKey {
  ExclusiveAnswerKey._(
    this._lines,
    this._nameOfEntity,
    this._entityCountByName,
  );

  /// One bundle line per `EXCLUSIVE` question: its three list titles and, per list, entity ids.
  final List<_ExclusiveLine> _lines;
  final Map<String, ({String name, int popularity})> _nameOfEntity;
  final Map<String, int> _entityCountByName;

  static ExclusiveAnswerKey? _cached;

  /// Reads the bundle once per test run; fails with a clear message when it is missing.
  static ExclusiveAnswerKey load() => _cached ??= _readBundle();

  /// The full English names of the list the captain picked, the best known first. Only names no
  /// other entity in the catalog shares, so typing one cannot be judged as someone else.
  List<String> namesOfPickedList({
    required List<String> titlesOfThreeLists,
    required int pickedList,
  }) {
    final line = _lines.firstWhere(
      (line) => line.matches(titlesOfThreeLists),
      orElse: () => throw StateError(
        'no EXCLUSIVE line in $liveExclusiveBundlePath has the lists $titlesOfThreeLists; '
        'is the server running the same bundle?',
      ),
    );
    final entities = [
      for (final id in line.entitiesByList[pickedList])
        if (_nameOfEntity[id] case final known?
            when _entityCountByName[known.name] == 1)
          (id: id, known: known),
    ]..sort((a, b) => b.known.popularity.compareTo(a.known.popularity));
    return [for (final entity in entities) entity.known.name];
  }
}

class _ExclusiveLine {
  _ExclusiveLine(this.titles, this.entitiesByList);

  /// The titles of the three lists in Arabic and English, the same positions as the server's.
  final List<Set<String>> titles;
  final List<List<String>> entitiesByList;

  bool matches(List<String> shownTitles) =>
      shownTitles.length == titles.length &&
      [
        for (var i = 0; i < titles.length; i++)
          titles[i].contains(shownTitles[i]),
      ].every((isSame) => isSame);
}

ExclusiveAnswerKey _readBundle() {
  final folder = Directory(liveExclusiveBundlePath);
  if (!folder.existsSync()) {
    throw StateError(
      'The EXCLUSIVE live check reads the dev bundle: $liveExclusiveBundlePath is missing. '
      'Run it from apps/mobile.',
    );
  }
  Iterable<Map<String, Object?>> readLines(String file) =>
      File('$liveExclusiveBundlePath/$file')
          .readAsLinesSync()
          .where((line) => line.trim().isNotEmpty)
          .map((line) => jsonDecode(line) as Map<String, Object?>);

  final nameOfEntity = <String, ({String name, int popularity})>{};
  final countByName = <String, int>{};
  for (final entity in readLines('catalog.jsonl')) {
    final name = (entity['names']! as Map<String, Object?>)['en'] as String?;
    if (name == null) continue;
    nameOfEntity[entity['externalRef']! as String] = (
      name: name,
      popularity: (entity['popularity'] as num?)?.toInt() ?? 0,
    );
    countByName[name] = (countByName[name] ?? 0) + 1;
  }
  final lines = <_ExclusiveLine>[];
  for (final question in readLines('questions.jsonl')) {
    if (question['gameType'] != 'EXCLUSIVE') continue;
    final lists =
        ((question['content']! as Map<String, Object?>)['lists']!
                as List<Object?>)
            .cast<Map<String, Object?>>();
    final answers =
        (question['answers']! as List<Object?>).cast<Map<String, Object?>>()
          ..sort((a, b) => (a['slot']! as num).compareTo(b['slot']! as num));
    lines.add(
      _ExclusiveLine(
        [
          for (final list in lists)
            (list['title']! as Map<String, Object?>).values
                .cast<String>()
                .toSet(),
        ],
        [
          for (final answer in answers)
            (answer['entities']! as List<Object?>).cast<String>(),
        ],
      ),
    );
  }
  return ExclusiveAnswerKey._(lines, nameOfEntity, countByName);
}
