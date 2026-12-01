import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts the times a page asked to load the player's profile again, for example on a pull to
/// refresh. The profile view model watches it, so the avatar in the top bar catches up after a
/// first load that failed offline, without the features importing each other (PO, 2026-11-30).
class PlayerProfileReloadRequestController extends Notifier<int> {
  @override
  int build() => 0;

  void requestReload() => state++;
}

final playerProfileReloadRequestProvider =
    NotifierProvider<PlayerProfileReloadRequestController, int>(
      PlayerProfileReloadRequestController.new,
    );
