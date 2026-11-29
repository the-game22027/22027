import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/network/profile_setup_interceptor.dart';

Response<Object?> _response(int status, Object? body) => Response(
  requestOptions: RequestOptions(path: '/v1/me/friends'),
  statusCode: status,
  data: body,
);

void main() {
  test('recognises only a 403 with the PROFILE_SETUP_REQUIRED code', () {
    expect(
      isProfileSetupRequired(
        _response(403, {'code': 'PROFILE_SETUP_REQUIRED'}),
      ),
      isTrue,
    );
    expect(
      isProfileSetupRequired(_response(403, {'code': 'FORBIDDEN'})),
      isFalse,
    );
    expect(
      isProfileSetupRequired(
        _response(401, {'code': 'PROFILE_SETUP_REQUIRED'}),
      ),
      isFalse,
    );
    expect(isProfileSetupRequired(null), isFalse);
  });
}
