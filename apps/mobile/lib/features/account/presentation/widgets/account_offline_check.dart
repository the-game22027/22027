import 'package:the_game/core/errors/app_error.dart';

/// True when [error] means the device could not reach the server (`OfflineStates.dc.html`).
bool isAccountOfflineError(Object error) =>
    error is ServerUnreachableError || error is RequestTimedOutError;
