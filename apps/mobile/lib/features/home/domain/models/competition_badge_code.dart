final _cleanAsciiCode = RegExp(r'^[A-Z0-9]{2,4}$');
final _latinLetters = RegExp(r'[A-Za-z]+');

const _knownCodes = <String, String>{
  'EPL_EG': 'EGY',
  'EGY-PL': 'EGY',
  'EGY_PL': 'EGY',
  'EGYPT': 'EGY',
  'UEFA-CL': 'UCL',
  'UEFA_CL': 'UCL',
  'CL': 'UCL',
  'UEFA-EL': 'UEL',
  'UEFA_EL': 'UEL',
  'ENG-PL': 'EPL',
  'ENG_PL': 'EPL',
  'LALIGA': 'LL',
  'ESP-LL': 'LL',
  'ESP_LL': 'LL',
  'PD': 'LL',
  'ITA-SA': 'SA',
  'ITA_SA': 'SA',
  'GER-BL': 'BL',
  'GER_BL': 'BL',
  'BL1': 'BL',
  'FRA-L1': 'L1',
  'FRA_L1': 'L1',
  'FL1': 'L1',
  'CAF-CL': 'CAF',
  'CAF_CL': 'CAF',
};

/// Resolves a short, clean crest badge code (e.g. `UCL`, `EGY`, `EPL`) without slicing Arabic words.
String resolveCompetitionBadge({
  required String competitionName,
  String? rawCode,
}) {
  final normalizedRaw = rawCode?.trim().toUpperCase() ?? '';
  if (normalizedRaw.isNotEmpty) {
    final mapped = _knownCodes[normalizedRaw];
    if (mapped != null) return mapped;
    if (_cleanAsciiCode.hasMatch(normalizedRaw)) return normalizedRaw;
  }

  final lower = competitionName.trim().toLowerCase();
  if (lower.contains('أبطال أوروبا') || lower.contains('champions league')) {
    return 'UCL';
  }
  if (lower.contains('الدوري الأوروبي') || lower.contains('europa league')) {
    return 'UEL';
  }
  if (lower.contains('المصري') || lower.contains('egypt')) {
    return 'EGY';
  }
  if (lower.contains('الإنجليزي') || lower.contains('premier league')) {
    return 'EPL';
  }
  if (lower.contains('الإسباني') || lower.contains('la liga')) {
    return 'LL';
  }
  if (lower.contains('الإيطالي') || lower.contains('serie a')) {
    return 'SA';
  }
  if (lower.contains('الألماني') || lower.contains('bundesliga')) {
    return 'BL';
  }
  if (lower.contains('الفرنسي') || lower.contains('ligue 1')) {
    return 'L1';
  }
  if (lower.contains('أبطال أفريقيا') ||
      lower.contains('أبطال إفريقيا') ||
      lower.contains('caf champions')) {
    return 'CAF';
  }
  if (lower.contains('كأس العالم') || lower.contains('world cup')) {
    return 'WC';
  }

  final latinMatch = _latinLetters.allMatches(competitionName).toList();
  if (latinMatch.isNotEmpty) {
    if (latinMatch.length >= 2) {
      final initials = latinMatch
          .take(3)
          .map((m) => m[0]![0].toUpperCase())
          .join();
      if (initials.length >= 2) return initials;
    }
    final word = latinMatch.first[0]!.toUpperCase();
    return word.length <= 3 ? word : word.substring(0, 3);
  }

  return '—';
}
