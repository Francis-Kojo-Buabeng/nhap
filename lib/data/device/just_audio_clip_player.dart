import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:nhap/domain/repositories/clip_player.dart';

class JustAudioClipPlayer implements ClipPlayer {
  final _player = AudioPlayer();

  @override
  Future<bool> load(String assetPath) async {
    try {
      await _player.setAsset(assetPath);
      return true;
    } on Object catch (error) {
      // A missing asset is a FlutterError, a damaged file a PlayerException.
      debugPrint('Could not open $assetPath: ${error.runtimeType}');
      return false;
    }
  }

  // just_audio's play() finishes only when the clip does, so do not wait.
  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> rewind() async {
    await _player.pause();
    await _player.seek(Duration.zero);
  }

  @override
  Stream<ClipProgress> get progress {
    // Listen to both. The position stream drops repeats, so on its own it can
    // miss a pause or the end of the clip.
    final subscriptions = <StreamSubscription<Object?>>[];
    late final StreamController<ClipProgress> controller;
    void update(Object? _) => controller.add((
      isPlaying: _player.playing,
      isFinished: _player.processingState == ProcessingState.completed,
      position: _player.position,
      duration: _player.duration,
    ));
    controller = StreamController(
      onListen: () => subscriptions.addAll([
        _player.playerStateStream.listen(update),
        _player.positionStream.listen(update),
      ]),
      onCancel: () => Future.wait([for (final s in subscriptions) s.cancel()]),
    );
    return controller.stream;
  }

  @override
  Future<void> dispose() => _player.dispose();
}
