import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The competitions the matches tab shows (artboard `CompetitionSheet`); none chosen = all. It
/// lives apart from the day's data so changing the day keeps the choice.
class MatchesCompetitionFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void choose(Set<String> competitionIds) => state = {...competitionIds};

  void clear() => state = const {};
}

final matchesCompetitionFilterProvider =
    NotifierProvider.autoDispose<MatchesCompetitionFilter, Set<String>>(
      MatchesCompetitionFilter.new,
    );
