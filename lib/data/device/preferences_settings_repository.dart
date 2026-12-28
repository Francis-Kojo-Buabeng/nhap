import 'package:flutter/foundation.dart';
import 'package:nhap/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesSettingsRepository implements SettingsRepository {
  static const _audioLanguage = 'audio_language';
  static const _welcomeSeen = 'welcome_seen';

  @override
  Future<String?> getAudioLanguageCode() async {
    try {
      return await SharedPreferencesAsync().getString(_audioLanguage);
    } on Object catch (error) {
      debugPrint('Could not read the audio language: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<void> saveAudioLanguageCode(String code) async {
    try {
      await SharedPreferencesAsync().setString(_audioLanguage, code);
    } on Object catch (error) {
      debugPrint('Could not save the audio language: ${error.runtimeType}');
    }
  }

  @override
  Future<bool> hasSeenWelcome() async {
    try {
      return await SharedPreferencesAsync().getBool(_welcomeSeen) ?? false;
    } on Object catch (error) {
      debugPrint('Could not read the welcome setting: ${error.runtimeType}');
      return true;
    }
  }

  @override
  Future<void> saveWelcomeSeen() async {
    try {
      await SharedPreferencesAsync().setBool(_welcomeSeen, true);
    } on Object catch (error) {
      debugPrint('Could not save the welcome setting: ${error.runtimeType}');
    }
  }
}
