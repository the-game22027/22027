import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/football/domain/models/match_page.dart';
import 'package:the_game/features/football/football_providers.dart';
import 'package:the_game/features/football/presentation/view_models/match_list_state.dart';
import 'package:the_game/features/football/presentation/view_models/match_list_view_model.dart';

import '../football_fixtures.dart';
import 'fake_football_repository.dart';

/// The view model over a fake repository: no HTTP, only the paging rules.
void main() {
  const filter = MatchListFilter(competitionId: 'c-1', pageSize: 2);
  late FakeFootballRepository repository;

  Future<ProviderContainer> loadFirstPage() async {
    repository = FakeFootballRepository({
      null: MatchPage(
        matches: [buildMatchSummary('m-1'), buildMatchSummary('m-2')],
        nextCursor: 'page-2',
      ),
      'page-2': MatchPage(
        matches: [buildMatchSummary('m-3')],
        nextCursor: null,
      ),
    });
    final container = ProviderContainer(
      overrides: [footballRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(matchListProvider(filter), (_, _) {});
    await container.read(matchListProvider(filter).future);
    return container;
  }

  test('loads pages with the same filter until the last one', () async {
    final container = await loadFirstPage();
    final viewModel = container.read(matchListProvider(filter).notifier);

    await viewModel.loadNextPage();
    await viewModel.loadNextPage(); // last page reached: no call

    final list = container.read(matchListProvider(filter)).value!;
    expect(list.matches.map((match) => match.id), ['m-1', 'm-2', 'm-3']);
    expect(list.hasMorePages, isFalse);
    expect(repository.fetchedPages.map((page) => page.cursor), [
      null,
      'page-2',
    ]);
    expect(repository.fetchedPages.last.competitionId, 'c-1');
    expect(repository.fetchedPages.last.limit, 2);
  });

  test('two calls at once load the next page only once', () async {
    final container = await loadFirstPage();
    final viewModel = container.read(matchListProvider(filter).notifier);

    await Future.wait([viewModel.loadNextPage(), viewModel.loadNextPage()]);

    expect(repository.fetchedPages, hasLength(2));
  });

  test('a failed next page keeps the loaded matches', () async {
    final container = await loadFirstPage();
    repository.failure = const ServerUnreachableError();

    await expectLater(
      container.read(matchListProvider(filter).notifier).loadNextPage(),
      throwsA(isA<ServerUnreachableError>()),
    );

    expect(
      container.read(matchListProvider(filter)).value?.matches,
      hasLength(2),
    );
  });
}
