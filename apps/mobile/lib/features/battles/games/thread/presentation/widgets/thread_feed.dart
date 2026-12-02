import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The colour of a feed line (`ThreadPlay`, its `tones`).
enum ThreadFeedTone {
  right(NightMatchColors.right),
  wrong(NightMatchColors.wrong),
  rival(NightMatchColors.rival),
  jump(NightMatchColors.accent),
  muted(NightMatchColors.muted);

  const ThreadFeedTone(this.color);

  final Color color;
}

/// The last thing that happened, under the rival's line: your right or wrong answer, the jump,
/// or the rival getting ahead. Every line comes from a server ack or event.
class ThreadFeed {
  const ThreadFeed(this.text, this.tone);

  final String text;
  final ThreadFeedTone tone;
}

/// What a `THREAD` player remembers of a round: the text they sent for each room the server
/// judged right (the path chips), their wrong answers for the lockout ladder, and the room
/// their jump skipped, kept for the reveal after the round is gone.
class ThreadRoundMemory {
  final Map<int, String> typedByRoom = {};
  int wrongAnswers = 0;
  int? jumpedFromRoom;
}

/// The lockout ladder in whole seconds (`lockoutMs` in the public config), empty without it.
List<int> readLockoutSeconds(Map<String, Object?> publicConfig) {
  final ladder = publicConfig['lockoutMs'];
  if (ladder is! List) return const [];
  return [
    for (final step in ladder)
      if (step is num) (step / 1000).round(),
  ];
}

/// The lockout after [wrongAnswers] wrong answers: 3, 6, 9 s, the last step repeating.
int? findLockoutSeconds(List<int> ladder, int wrongAnswers) =>
    ladder.isEmpty ? null : ladder[wrongAnswers.clamp(0, ladder.length - 1)];

/// The feed line in its tone, centred (`ThreadPlay`, `feedText`).
class ThreadFeedLine extends StatelessWidget {
  const ThreadFeedLine({required this.feed, super.key});

  final ThreadFeed feed;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: SizedBox(
      height: 30,
      child: Center(
        child: Text(
          feed.text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.matchText.label.copyWith(
            fontSize: 12.5,
            color: feed.tone.color,
          ),
        ),
      ),
    ),
  );
}
