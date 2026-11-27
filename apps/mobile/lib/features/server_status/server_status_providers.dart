/// The server status composition root: service and repository providers. Tests override
/// [healthRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/server_status/data/repositories/api_health_repository.dart';
import 'package:the_game/features/server_status/data/services/health_service.dart';
import 'package:the_game/features/server_status/domain/repositories/health_repository.dart';

final healthServiceProvider = Provider<HealthService>(
  (ref) => HealthService(ref.watch(apiClientProvider).getOpsApi()),
);

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => ApiHealthRepository(ref.watch(healthServiceProvider)),
);
