import 'package:the_game/core/errors/api_problem.dart';

/// Every failure a feature can see from the network. Plain Dart, so the domain layer may use it;
/// dio exceptions become these in `core/network/send_request.dart`.
sealed class AppError implements Exception {
  const AppError();
}

/// The server answered with an error status.
class ApiProblemError extends AppError {
  const ApiProblemError(this.problem);

  final ApiProblem problem;

  @override
  String toString() => 'ApiProblemError($problem)';
}

/// No connection could be made (server down, wrong URL, no network).
class ServerUnreachableError extends AppError {
  const ServerUnreachableError();
}

class RequestTimedOutError extends AppError {
  const RequestTimedOutError();
}

/// The server answered 2xx but the body did not match the contract, or something unexpected broke.
class UnexpectedResponseError extends AppError {
  const UnexpectedResponseError(this.cause);

  final Object? cause;

  @override
  String toString() => 'UnexpectedResponseError($cause)';
}

/// True when [error] means the device could not reach the server: screens show the offline
/// state (artboard `OfflineStates`) instead of a server problem.
bool isOfflineError(Object error) =>
    error is ServerUnreachableError || error is RequestTimedOutError;
