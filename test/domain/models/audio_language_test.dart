import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/audio_language.dart';

void main() {
  test('the six languages are in the agreed order', () {
    expect(AudioLanguage.values.map((l) => l.code), [
      'en',
      'tw',
      'ga',
      'ee',
      'dag',
      'ha',
    ]);
    expect(AudioLanguage.values.where((l) => l.isAvailable), [
      AudioLanguage.english,
      AudioLanguage.twi,
    ]);
  });

  test('a missing, unknown or unavailable code means English', () {
    expect(AudioLanguage.fromCode('tw'), AudioLanguage.twi);
    for (final code in [null, '', 'fr', 'TW', 'ga', 'ha']) {
      expect(AudioLanguage.fromCode(code), AudioLanguage.english);
    }
  });
}
