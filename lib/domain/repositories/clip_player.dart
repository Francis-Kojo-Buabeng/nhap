/// Where a clip is. [duration] is null until the clip has loaded.
typedef ClipProgress = ({
  bool isPlaying,
  bool isFinished,
  Duration position,
  Duration? duration,
});

/// Plays one bundled audio file. Needs no internet.
abstract interface class ClipPlayer {
  /// Gets the file ready without playing it. False if it cannot be opened.
  Future<bool> load(String assetPath);

  /// Continues from where the clip was paused.
  Future<void> play();
  Future<void> pause();

  /// Stops, and goes back to the start.
  Future<void> rewind();

  Stream<ClipProgress> get progress;

  /// Stops the sound and frees the player. It cannot be used again.
  Future<void> dispose();
}
