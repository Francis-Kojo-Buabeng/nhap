import 'package:flutter/foundation.dart';
import 'package:nhap/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesSettingsRepository implements SettingsRepository {
  static const _audioLanguage = 'audio_language';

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
}
