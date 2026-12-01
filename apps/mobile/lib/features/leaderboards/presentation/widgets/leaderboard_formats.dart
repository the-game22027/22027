import 'package:intl/intl.dart';

final _westernDigitsFormat = NumberFormat.decimalPattern('en_US');

/// `1,240`: points with Western digits and thousands separators, whatever the language.
String formatLeaderboardPoints(int points) =>
    _westernDigitsFormat.format(points);

/// The first letter of a name for an avatar, `?` for an empty name.
String findLeaderboardInitial(String displayName) {
  final trimmed = displayName.trim();
  return trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first);
}
