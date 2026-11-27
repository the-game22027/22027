/// Leaderboard payloads and domain fixtures shared by the leaderboards tests.
library;

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';

Map<String, Object?> periodJson({String key = '2026-W46'}) => {
  'kind': 'WEEKLY',
  'key': key,
  'startsAt': '2026-11-16T00:00:00Z',
  'endsAt': '2026-11-23T00:00:00Z',
  'status': 'OPEN',
};

Map<String, Object?> rowJson(int rank, {bool isMe = false}) => {
  'rank': rank,
  'points': 100 - rank,
  'isMe': isMe,
  'user': {
    'id': 'u-$rank',
    'displayName': 'User $rank',
    'username': null,
    'avatarUrl': null,
  },
};

LeaderboardPeriod buildPeriod({String key = '2026-W46'}) => LeaderboardPeriod(
  kind: LeaderboardKind.weekly,
  key: key,
  startsAt: DateTime.utc(2026, 11, 16),
  endsAt: DateTime.utc(2026, 11, 23),
  status: LeaderboardPeriodStatus.open,
);

LeaderboardRow buildRow(int rank, {bool isMe = false}) => LeaderboardRow(
  rank: rank,
  user: PublicUser(id: 'u-$rank', displayName: 'User $rank'),
  points: 100 - rank,
  isMe: isMe,
);

const arabicSampleNames = [
  'سيف الدين',
  'نور',
  'أحمد ط',
  'ليلى',
  'مازن',
  'رنا',
  'كريم سامي',
  'هشام',
  'فرح',
];

const englishSampleNames = [
  'Seif El-Din',
  'Nour',
  'Ahmed T',
  'Laila',
  'Mazen',
  'Rana',
  'Karim Sami',
  'Hesham',
  'Farah',
];

List<LeaderboardRow> buildSampleRows(List<String> names, {int top = 420}) => [
  for (var index = 0; index < names.length; index++)
    LeaderboardRow(
      rank: index + 1,
      user: PublicUser(id: 'u-$index', displayName: names[index]),
      points: top - index * 17,
      isMe: false,
    ),
];
