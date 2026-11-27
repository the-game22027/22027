import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/predictions_providers.dart';
import 'package:the_game/features/predictions/presentation/view_models/own_prediction_view_model.dart';

import '../prediction_fixtures.dart';
import 'fake_predictions_repository.dart';

void main() {
  Future<ProviderContainer> createContainer(
    FakePredictionsRepository repository,
  ) async {
    final container = ProviderContainer(
      overrides: [predictionsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(ownPredictionProvider('m-1'), (_, _) {});
    await container.read(ownPredictionProvider('m-1').future);
    return container;
  }

  test('submitting stores the saved prediction in state', () async {
    final repository = FakePredictionsRepository();
    final container = await createContainer(repository);

    expect(container.read(ownPredictionProvider('m-1')).value, isNull);

    await container
        .read(ownPredictionProvider('m-1').notifier)
        .submitExactScore(homeGoals: 3, awayGoals: 0);

    expect(repository.submissions, hasLength(1));
    expect(repository.submissions.single.matchId, 'm-1');
    expect(repository.submissions.single.picks, const [
      ExactScorePick(home: 3, away: 0),
    ]);
    expect(
      container.read(ownPredictionProvider('m-1')).value?.exactScore?.home,
      3,
    );
  });

  test(
    'a locked match keeps the previous prediction and surfaces the code',
    () async {
      final repository =
          FakePredictionsRepository(
              initialPrediction: buildPrediction(home: 2, away: 1),
            )
            ..submitFailure = const ApiProblemError(
              ApiProblem(
                status: 409,
                code: 'PREDICTION_LOCKED',
                title: 'Locked',
              ),
            );
      final container = await createContainer(repository);

      await expectLater(
        container
            .read(ownPredictionProvider('m-1').notifier)
            .submitExactScore(homeGoals: 0, awayGoals: 0),
        throwsA(
          isA<ApiProblemError>().having(
            (error) => error.problem.code,
            'code',
            'PREDICTION_LOCKED',
          ),
        ),
      );
      expect(
        container.read(ownPredictionProvider('m-1')).value?.exactScore?.home,
        2,
      );
    },
  );

  test('negative goals are refused before calling the repository', () async {
    final repository = FakePredictionsRepository();
    final container = await createContainer(repository);

    expect(
      () => container
          .read(ownPredictionProvider('m-1').notifier)
          .submitExactScore(homeGoals: -1, awayGoals: 0),
      throwsArgumentError,
    );
    expect(repository.submissions, isEmpty);
  });
}
