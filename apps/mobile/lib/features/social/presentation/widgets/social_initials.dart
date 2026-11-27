import 'package:flutter/widgets.dart';

/// Up to two initial characters from a player's display name for `PlayerAvatar`.
String initialsForDisplayName(String displayName, {required bool isRtl}) {
  final parts = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return isRtl ? '؟' : '?';
  if (parts.length == 1) return parts.first.characters.first;
  return '${parts[0].characters.first} ${parts[1].characters.first}';
}
