import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/domain/models/audio_language.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/domain/repositories/clip_player.dart';
import 'package:nhap/features/sos/emergency_providers.dart';

/// Whether to show the audio controls. English is what the others fall back
/// to, so a guide without it has no audio yet.
bool hasRecording(KnowledgePack guide) =>
    guide.audioAssets.containsKey(AudioLanguage.english.code);

/// The language for first-aid audio, kept on this phone.
final audioLanguageProvider =
    NotifierProvider<AudioLanguageNotifier, AudioLanguage>(
      AudioLanguageNotifier.new,
    );

class AudioLanguageNotifier extends Notifier<AudioLanguage> {
  bool _hasChosen = false;

  @override
  AudioLanguage build() {
    unawaited(_readSaved());
    return AudioLanguage.english;
  }

  Future<void> _readSaved() async {
    final code = await ref
        .read(settingsRepositoryProvider)
        .getAudioLanguageCode();
    // A choice made while reading is newer than the saved one.
    if (ref.mounted && !_hasChosen) state = AudioLanguage.fromCode(code);
  }

  void choose(AudioLanguage language) {
    _hasChosen = true;
    state = language;
    unawaited(
      ref.read(settingsRepositoryProvider).saveAudioLanguageCode(language.code),
    );
  }
}

/// False only when the phone has no connection at all.
final isConnectedProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(connectionRepositoryProvider).watchIsConnected(),
);

/// The state of one guide's audio in the chosen language.
class GuideAudio {
  const GuideAudio({
    this.isMissing = false,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration,
  });

  /// There is no recording in this language, or it cannot be opened.
  final bool isMissing;
  final bool isPlaying;
  final Duration position;
  final Duration? duration;

  bool get isStarted => isPlaying || position > Duration.zero;
}

/// One player for each open guide. Leaving the guide stops it, and so does
/// changing the language, because both make this provider start again.
final guideAudioProvider = NotifierProvider.autoDispose
    .family<GuideAudioNotifier, GuideAudio, String>(GuideAudioNotifier.new);

class GuideAudioNotifier extends Notifier<GuideAudio> {
  GuideAudioNotifier(this.guideId);

  final String guideId;

  // Not final: a new language runs build again on this same object.
  late ClipPlayer _player;
  late Future<bool> _isLoaded;

  @override
  GuideAudio build() {
    final language = ref.watch(audioLanguageProvider);
    // Watch only the file's path: guides are read again after the first launch
    // screen, and that must not stop a clip that is playing.
    final path = ref.watch(
      guidesProvider.select(
        (guides) => guides.value
            ?.where((guide) => guide.id == guideId)
            .firstOrNull
            ?.audioAssets[language.code],
      ),
    );
    final player = _player = ref.watch(clipPlayerFactoryProvider)();
    ref.onDispose(player.dispose);
    if (path == null) {
      _isLoaded = Future.value(false);
      return const GuideAudio(isMissing: true);
    }
    final progress = player.progress.listen(_update);
    ref.onDispose(progress.cancel);
    _isLoaded = _load(player, path);
    return const GuideAudio();
  }

  Future<bool> _load(ClipPlayer player, String path) async {
    final isLoaded = await player.load(path);
    // The language may have changed while the file was opening.
    if (!ref.mounted || player != _player) return false;
    if (!isLoaded) state = const GuideAudio(isMissing: true);
    return isLoaded;
  }

  void _update(ClipProgress clip) {
    if (!ref.mounted || state.isMissing) return;
    if (clip.isFinished) {
      state = GuideAudio(duration: clip.duration); // "Listen" again.
      unawaited(_player.rewind());
      return;
    }
    state = GuideAudio(
      isPlaying: clip.isPlaying,
      position: clip.position,
      duration: clip.duration,
    );
  }

  Future<void> play() async {
    final player = _player;
    if (await _isLoaded && ref.mounted) await player.play();
  }

  Future<void> pause() => _player.pause();
}
