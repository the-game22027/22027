/// The IMPOSTER numbers the server publishes in the battle's config (`08` §18.6). They only
/// decide what the screen says ("15 ثانية", "+2"); the server runs every clock and every point.
class ImposterSettings {
  const ImposterSettings(this._config);

  final Map<String, Object?> _config;

  int? _read(List<String> path) {
    Object? node = _config;
    for (final key in path) {
      node = node is Map ? node[key] : null;
    }
    return node is num ? node.toInt() : null;
  }

  int? get clueMs => _read(['clueMs']);
  int? get guessMs => _read(['guessMs']);
  int? get voteMs => _read(['voteMs']);
  int get guessSeconds => (guessMs ?? 15000) ~/ 1000;
  int get rightGuessPoints => _read(['points', 'rightGuess']) ?? 2;
}
