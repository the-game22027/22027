/// The predictions composition root: which service and repository the app uses. Tests override
/// [predictionsRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/predictions/data/repositories/api_predictions_repository.dart';
import 'package:the_game/features/predictions/data/services/predictions_service.dart';
import 'package:the_game/features/predictions/domain/repositories/predictions_repository.dart';

final predictionsServiceProvider = Provider<PredictionsService>(
  (ref) => PredictionsService(ref.watch(apiClientProvider).getPredictionsApi()),
);

final predictionsRepositoryProvider = Provider<PredictionsRepository>(
  (ref) => ApiPredictionsRepository(ref.watch(predictionsServiceProvider)),
);
