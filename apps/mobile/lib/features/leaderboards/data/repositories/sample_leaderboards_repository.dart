import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';
import 'package:the_game/features/leaderboards/domain/repositories/leaderboards_repository.dart';

/// Made-up players for development (`useSampleLeaderboard` in `config/dev.json`): a full board for
/// every period and both categories, with the signed-in player somewhere in the middle, so the
/// ranking's design can be judged without a seeded database. Never used in the prod flavor.
class SampleLeaderboardsRepository implements LeaderboardsRepository {
  const SampleLeaderboardsRepository();

  static const _names = [
    'سيف الدين',
    'نور',
    'أحمد طارق',
    'ليلى',
    'مازن',
    'رنا',
    'سفيان',
    'كريم سامي',
    'هشام',
    'فرح',
    'يوسف',
    'دينا',
    'عمر',
    'سلمى',
    'مصطفى',
    'هنا',
    'باسل',
    'جنى',
    'زياد',
    'مريم',
    'آدم',
    'تاليا',
    'خالد',
    'لمى',
  ];

  /// The signed-in player's place in the sample.
  static const _myIndex = 6;

  List<LeaderboardRow> _board(
    LeaderboardKind kind,
    LeaderboardCategory category,
  ) {
    // Longer periods hold more points; the two categories differ so a switch visibly changes.
    final scale = switch (kind) {
      LeaderboardKind.weekly => 1,
      LeaderboardKind.monthly => 4,
      LeaderboardKind.seasonal => 20,
      LeaderboardKind.allTime => 60,
    };
    final shift = category == LeaderboardCategory.battles ? 5 : 0;
    return [
      for (var index = 0; index < _names.length; index++)
        LeaderboardRow(
          rank: index + 1,
          user: PublicUser(
            id: 'sample-$index',
            displayName: _names[(index + shift) % _names.length],
          ),
          points: (420 - index * 14 - (index * index) ~/ 3) * scale,
          isMe: (index + shift) % _names.length == _myIndex,
        ),
    ];
  }

  @override
  Future<List<LeaderboardPeriod>> fetchPeriods(LeaderboardKind kind) async => [
    _period(kind),
  ];

  @override
  Future<LeaderboardPage> fetchPage({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
    int? limit,
    String? cursor,
  }) async => LeaderboardPage(
    period: _period(kind),
    category: category,
    rows: _board(kind, category),
    nextCursor: null,
  );

  @override
  Future<MyRank> fetchMyRank({
    required LeaderboardKind kind,
    required LeaderboardCategory category,
    String periodKey = currentLeaderboardPeriodKey,
  }) async {
    final rows = _board(kind, category);
    final mine = rows.firstWhere((row) => row.isMe);
    return MyRank(
      rank: mine.rank,
      points: mine.points,
      around: [
        for (final row in rows)
          if ((row.rank - mine.rank).abs() <= 2) row,
      ],
    );
  }

  LeaderboardPeriod _period(LeaderboardKind kind) => LeaderboardPeriod(
    kind: kind,
    key: currentLeaderboardPeriodKey,
    startsAt: DateTime.utc(2026, 12),
    endsAt: DateTime.utc(2027, 1),
    status: LeaderboardPeriodStatus.open,
  );
}
