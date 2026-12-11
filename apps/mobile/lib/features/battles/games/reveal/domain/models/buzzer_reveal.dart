/// A name or number the server shows in a round's reveal: the answer, or what a player said.
class RevealedAnswer {
  const RevealedAnswer({required this.label, this.logoUrl});

  /// The entity's name in the viewer's language, the number, or the text a player typed.
  final String label;

  /// The club's crest, or a national team's or country's flag (`EntityRef.logoUrl`): an https
  /// URL, only when the server has one.
  final String? logoUrl;
}

/// The reveal of a reveal-and-buzz round (`round:result`, `WEBSOCKET.md`): every step of the
/// question, its answer, what each player said and, in البازر, why.
class BuzzerReveal {
  const BuzzerReveal({
    required this.steps,
    this.answer,
    this.playerAnswers = const {},
    this.explanation,
  });

  final List<String> steps;
  final RevealedAnswer? answer;

  /// By participant id: right answers always, wrong ones when the server shows them (DEC-60).
  final Map<String, RevealedAnswer> playerAnswers;

  /// Why the answer is right, in the viewer's language; البازر only, when the question has one.
  final String? explanation;

  String get question => steps.join(' ');
}

/// Reads `round:result.reveal` of a reveal-and-buzz round. A part it cannot read is left out, so
/// an odd answer never hides the rest of the result.
BuzzerReveal readBuzzerReveal(Map<String, Object?> reveal) {
  final steps = reveal['steps'];
  final playerAnswers = reveal['playerAnswers'];
  return BuzzerReveal(
    steps: [
      if (steps is List)
        for (final step in steps)
          if (step is String) step,
    ],
    answer: _readRevealedAnswer(reveal['answer']),
    playerAnswers: {
      if (playerAnswers is Map)
        for (final MapEntry(:key, :value) in playerAnswers.entries)
          if (key is String) key: ?_readRevealedAnswer(value),
    },
    explanation: _readText(reveal['explanation']),
  );
}

/// `EntityRef` (`{ entityId, name, logoUrl? }`), `{ number }` or `{ text }`.
RevealedAnswer? _readRevealedAnswer(Object? json) {
  if (json is! Map) return null;
  final number = json['number'];
  final label =
      _readText(json['name']) ??
      (number is num ? _formatNumber(number) : null) ??
      _readText(json['text']);
  if (label == null) return null;
  return RevealedAnswer(label: label, logoUrl: _readHttpsUrl(json['logoUrl']));
}

String? _readText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

String _formatNumber(num number) =>
    number is double && number == number.truncateToDouble()
    ? number.toInt().toString()
    : number.toString();

/// Only an https URL is kept: anything else never reaches an image loader.
String? _readHttpsUrl(Object? value) {
  final text = _readText(value);
  final uri = text == null ? null : Uri.tryParse(text);
  final isHttps = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  return isHttps ? text : null;
}
