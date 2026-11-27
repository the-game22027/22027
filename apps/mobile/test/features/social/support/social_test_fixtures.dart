import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/known_problem_error.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';

Map<String, Object?> userJson(String id, {String? username}) => {
  'id': id,
  'displayName': 'User $id',
  'username': username,
  'avatarUrl': null,
};

Map<String, Object?> requestJson({String status = 'PENDING'}) => {
  'id': 'req-1',
  'from': userJson('u-1'),
  'to': userJson('u-2', username: 'bob'),
  'status': status,
  'createdAt': '2026-11-17T10:00:00Z',
};

Map<String, Object?> connectedPage() => {
  'items': [
    {'user': userJson('u-3'), 'since': '2026-11-01T08:00:00Z'},
  ],
  'nextCursor': 'next-1',
};

Matcher failsWith(SocialFailureReason reason) => throwsA(
  isA<KnownProblemError<SocialFailureReason>>().having(
    (error) => error.reason,
    'reason',
    reason,
  ),
);
