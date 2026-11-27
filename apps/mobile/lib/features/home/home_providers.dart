/// The home composition root: which service and repository the app uses. Tests override
/// [homeRepositoryProvider] with a fake.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/home/data/repositories/api_home_repository.dart';
import 'package:the_game/features/home/data/services/home_service.dart';
import 'package:the_game/features/home/domain/repositories/home_repository.dart';

final homeServiceProvider = Provider<HomeService>(
  (ref) => HomeService(ref.watch(apiClientProvider).getMeApi()),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => ApiHomeRepository(ref.watch(homeServiceProvider)),
);
