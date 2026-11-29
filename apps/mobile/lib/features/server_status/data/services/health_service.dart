import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';

/// Calls `/health/ready` on the generated ops client and returns its HTTP status code.
class HealthService {
  const HealthService(this._opsApi);

  final OpsApi _opsApi;

  /// Returns the HTTP status code, or `null` when the server could not be reached.
  Future<int?> fetchReadinessStatusCode() async {
    try {
      return (await _opsApi.healthControllerReady()).statusCode;
    } on DioException catch (exception) {
      // The contract types this body as a bare `object`, which the generated client cannot
      // parse, so even a 200 ends up here. The status code alone answers "is it ready?".
      return exception.response?.statusCode;
    }
  }
}
