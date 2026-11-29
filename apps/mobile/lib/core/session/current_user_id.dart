import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/core/network/send_request.dart';

/// The signed-in player's id (`GET /v1/me`), for screens that must tell "me" from the others,
/// like a room's member list. Read once per sign-in.
final currentUserIdProvider = FutureProvider<String>((ref) async {
  final meApi = ref.watch(apiClientProvider).getMeApi();
  final me = await sendRequestAndReadData(meApi.meControllerGetMeV1);
  return me.id;
});
