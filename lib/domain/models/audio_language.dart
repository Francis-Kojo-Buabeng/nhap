/// The languages for first-aid audio, in the order every screen shows them.
/// Menus and written steps stay in English.
///
/// To add one later: bundle its audio files, list them in each guide's
/// `audioAssets`, and set [isAvailable] to true.
enum AudioLanguage {
  english('en', 'English', isAvailable: true),
  twi('tw', 'Twi', isAvailable: true),
  ga('ga', 'Ga', isAvailable: false),
  ewe('ee', 'Ewe', isAvailable: false),
  dagbani('dag', 'Dagbani', isAvailable: false),
  hausa('ha', 'Hausa', isAvailable: false);

  const AudioLanguage(this.code, this.label, {required this.isAvailable});

  /// English when [code] is missing, unknown or not available yet.
  factory AudioLanguage.fromCode(String? code) => values.firstWhere(
    (language) => language.code == code && language.isAvailable,
    orElse: () => english,
  );

  /// Saved on the phone, in `users.preferredLanguage`, and used as the key in
  /// a guide's `audioAssets`.
  final String code;
  final String label;
  final bool isAvailable;
}
