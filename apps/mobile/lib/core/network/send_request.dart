import 'dart:io';

import 'package:dio/dio.dart';

import 'package:the_game/core/errors/api_problem.dart';
import 'package:the_game/core/errors/app_error.dart';

/// A dio failure as the [AppError] a feature can handle. Dio types never leave `core/`.
AppError convertDioExceptionToAppError(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const RequestTimedOutError();
    case DioExceptionType.connectionError:
      return const ServerUnreachableError();
    case DioExceptionType.badResponse:
      final response = exception.response;
      return ApiProblemError(
        ApiProblem.fromResponseBody(
          status: response?.statusCode ?? 0,
          body: response?.data,
        ),
      );
    case DioExceptionType.unknown:
      if (exception.error is SocketException) {
        return const ServerUnreachableError();
      }
      return UnexpectedResponseError(exception.error ?? exception);
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
      return UnexpectedResponseError(exception);
  }
}

/// Runs a generated-client call and returns its body, or throws an [AppError].
Future<T> sendRequestAndReadData<T>(
  Future<Response<T>> Function() sendRequest,
) async {
  final Response<T> response;
  try {
    response = await sendRequest();
  } on DioException catch (exception) {
    throw convertDioExceptionToAppError(exception);
  }
  final data = response.data;
  if (data == null) {
    throw const UnexpectedResponseError('response body was empty');
  }
  return data;
}

/// Same as [sendRequestAndReadData] for endpoints that answer `204 No Content`.
Future<void> sendRequestWithoutData(
  Future<Response<void>> Function() sendRequest,
) async {
  try {
    await sendRequest();
  } on DioException catch (exception) {
    throw convertDioExceptionToAppError(exception);
  }
}
