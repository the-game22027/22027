/// The public rules the server sends with `battle:found` and `segment:start` (`08` §23.6), read
/// only to draw how much of a timer is left or how fast the reveal plays.
Duration? readExclusiveDuration(Map<String, Object?> config, String key) =>
    switch (config[key]) {
      final num milliseconds => Duration(milliseconds: milliseconds.toInt()),
      _ => null,
    };

int? readExclusiveCount(Map<String, Object?> config, String key) =>
    switch (config[key]) {
      final num count => count.toInt(),
      _ => null,
    };

/// How long one row of the reveal stays alone on stage (`revealStepMs`, 650 ms by default).
const defaultExclusiveRevealStep = Duration(milliseconds: 650);
