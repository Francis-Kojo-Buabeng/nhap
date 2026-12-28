import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/domain/models/audio_language.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/first_aid/audio_language_sheet.dart';
import 'package:nhap/features/first_aid/guide_audio.dart';

/// The audio area of every guide. A guide with no recordings gets one short
/// line and no buttons, so nobody taps a button that does nothing.
class AudioPanel extends StatelessWidget {
  const AudioPanel(this.guide, {super.key});

  final KnowledgePack guide;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.primaryTint,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: hasRecording(guide)
        ? _Controls(guide)
        : const SecondaryText('Audio coming soon. Follow the steps below.'),
  );
}

/// Chooses the audio language and plays the guide. Needs no internet.
class _Controls extends ConsumerWidget {
  const _Controls(this.guide);

  final KnowledgePack guide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(audioLanguageProvider);
    final audio = ref.watch(guideAudioProvider(guide.id));
    final isOffline = ref.watch(isConnectedProvider).value == false;
    final recorded = AudioLanguage.values
        .where((l) => l.isAvailable && guide.audioAssets.containsKey(l.code))
        .map((l) => l.label);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (isOffline)
          _Notice(
            recorded.length == 1
                ? 'No internet. ${recorded.first} audio still plays.'
                : 'No internet. ${recorded.join(' and ')} audio still play.',
          ),
        _LanguageButton(
          language: language,
          onPressed: () => _openPicker(context, ref),
        ),
        if (audio.isMissing)
          _Notice(
            '${language.label} audio is not available for this guide.',
            action: language == AudioLanguage.english
                ? null
                : FilledButton(
                    style: _buttonStyle,
                    onPressed: () => _playInEnglish(ref),
                    child: const Text('Play in English'),
                  ),
          )
        else ...[
          _PlayButton(guideId: guide.id, language: language, audio: audio),
          if (audio.isStarted) _Progress(language: language, audio: audio),
        ],
      ],
    );
  }

  Future<void> _openPicker(BuildContext context, WidgetRef ref) async {
    // Take the notifier first: this widget may be gone when the sheet closes.
    final languages = ref.read(audioLanguageProvider.notifier);
    unawaited(ref.read(guideAudioProvider(guide.id).notifier).pause());
    final chosen = await showAudioLanguageSheet(
      context,
      selected: ref.read(audioLanguageProvider),
    );
    if (chosen != null) languages.choose(chosen);
  }

  void _playInEnglish(WidgetRef ref) {
    ref.read(audioLanguageProvider.notifier).choose(AudioLanguage.english);
    // Reading it now gives the new, English player.
    unawaited(ref.read(guideAudioProvider(guide.id).notifier).play());
  }
}

final _buttonStyle = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
  textStyle: const TextStyle(
    fontFamily: 'SourceSans3',
    fontWeight: FontWeight.w700,
    fontSize: 18,
  ),
);

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.language, required this.onPressed});

  final AudioLanguage language;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: AppColors.card,
      foregroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: Theme.of(context).textTheme.bodyMedium,
    ),
    onPressed: onPressed,
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          const Text(
            'Audio language',
            style: TextStyle(color: AppColors.secondary),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(
                child: Text(
                  language.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, size: 20),
            ],
          ),
        ],
      ),
    ),
  );
}

class _PlayButton extends ConsumerWidget {
  const _PlayButton({
    required this.guideId,
    required this.language,
    required this.audio,
  });

  final String guideId;
  final AudioLanguage language;
  final GuideAudio audio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.read(guideAudioProvider(guideId).notifier);
    return FilledButton.icon(
      style: _buttonStyle,
      onPressed: audio.isPlaying ? player.pause : player.play,
      icon: Icon(audio.isPlaying ? Icons.pause : Icons.play_arrow),
      label: Text(switch (audio) {
        GuideAudio(isPlaying: true) => 'Pause',
        GuideAudio(isStarted: true) => 'Resume in ${language.label}',
        _ => 'Listen in ${language.label}',
      }),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.language, required this.audio});

  final AudioLanguage language;
  final GuideAudio audio;

  @override
  Widget build(BuildContext context) {
    final duration = audio.duration;
    final total = duration?.inMilliseconds ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: total == 0
                ? 0
                : (audio.position.inMilliseconds / total).clamp(0, 1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: AppColors.primaryTrack,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Semantics(
              liveRegion: true,
              child: SecondaryText(
                audio.isPlaying
                    ? 'Playing in ${language.label}'
                    : 'Paused, ${language.label}',
              ),
            ),
            if (duration != null)
              SecondaryText(
                '${clipTime(audio.position)} of ${clipTime(duration)}',
              ),
          ],
        ),
      ],
    );
  }
}

/// For example 0:48.
String clipTime(Duration time) =>
    '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}';

/// An amber box for something the person should know, with a way out.
class _Notice extends StatelessWidget {
  const _Notice(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.pendingTint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.pending,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?action,
      ],
    ),
  );
}
