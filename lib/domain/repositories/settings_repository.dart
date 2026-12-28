/// Choices kept on this phone. They work for guests and with no internet.
abstract interface class SettingsRepository {
  /// The saved audio language code, or null if there is none or it cannot be
  /// read. Never throws.
  Future<String?> getAudioLanguageCode();

  /// Never throws: a choice that cannot be saved still applies until the app
  /// closes.
  Future<void> saveAudioLanguageCode(String code);

  /// Whether the first-run screens are done. Never throws. True when it cannot
  /// be read, because a tour must never stand between a person and help.
  Future<bool> hasSeenWelcome();

  /// Never throws. If it cannot be saved, the tour shows again next time.
  Future<void> saveWelcomeSeen();
}
