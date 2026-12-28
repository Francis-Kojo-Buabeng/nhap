import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/theme/app_theme.dart';
import 'package:nhap/domain/models/audio_language.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/first_aid/audio_panel.dart';
import 'package:nhap/features/first_aid/guide_audio.dart';
import 'package:nhap/features/first_aid/guide_screen.dart';

import '../../support/fakes.dart';

const _both = {'en': 'burns_en.mp3', 'tw': 'burns_tw.mp3'};

/// What one test can see: every player made, and the saved language.
class _Phone {
  _Phone({String? savedCode}) : settings = FakeSettingsRepository(savedCode);

  final players = <FakeClipPlayer>[];
  final FakeSettingsRepository settings;

  FakeClipPlayer get player => players.last;
}

Future<_Phone> _open(
  WidgetTester tester, {
  Map<String, String> audio = _both,
  KnowledgeKind kind = KnowledgeKind.emergency,
  String? savedCode,
  bool isConnected = true,
  Set<String> unreadable = const {},
  int stepCount = 1,
}) async {
  final phone = _Phone(savedCode: savedCode);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        emergencyRepositoryProvider.overrideWithValue(
          FakeEmergencyRepository(
            guides: [
              buildGuide(
                'burns',
                kind: kind,
                audioAssets: audio,
                stepCount: stepCount,
              ),
            ],
          ),
        ),
        settingsRepositoryProvider.overrideWithValue(phone.settings),
        connectionRepositoryProvider.overrideWithValue(
          FakeConnectionRepository(isConnected: isConnected),
        ),
        clipPlayerFactoryProvider.overrideWithValue(() {
          final player = FakeClipPlayer(unreadable: unreadable);
          phone.players.add(player);
          return player;
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const GuideScreen(guideId: 'burns'),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, 'Open');
  return phone;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a guide with no recording says so, with nothing to tap', (
    tester,
  ) async {
    // English is what Twi falls back to, so Twi alone is not enough.
    for (final audio in [
      const <String, String>{},
      const {'tw': 'burns_tw.mp3'},
    ]) {
      final phone = await _open(tester, audio: audio, isConnected: false);
      final panel = find.byType(AudioPanel);
      expect(
        find.descendant(
          of: panel,
          matching: find.text('Audio coming soon. Follow the steps below.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: panel,
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
        findsNothing,
      );
      expect(find.textContaining('No internet'), findsNothing);
      expect(phone.players, isEmpty);
    }
  });

  testWidgets('listen, pause, resume, and start again at the end', (
    tester,
  ) async {
    final phone = await _open(tester);
    expect(phone.player.path, 'burns_en.mp3');
    expect(phone.player.isPlaying, isFalse);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await _tap(tester, 'Listen in English');
    phone.player.moveTo(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(find.text('Playing in English'), findsOneWidget);
    expect(find.text('0:12 of 0:48'), findsOneWidget);

    await _tap(tester, 'Pause');
    expect(phone.player.isPlaying, isFalse);
    expect(find.text('Paused, English'), findsOneWidget);
    await _tap(tester, 'Resume in English');
    expect(phone.player.isPlaying, isTrue);
    expect(phone.player.position, const Duration(seconds: 12));

    phone.player.moveTo(FakeClipPlayer.duration);
    await tester.pumpAndSettle();
    expect(find.text('Listen in English'), findsOneWidget);
    expect(phone.player.position, Duration.zero);
  });

  testWidgets('opening the picker pauses, and closing it keeps the place', (
    tester,
  ) async {
    final phone = await _open(tester);
    await _tap(tester, 'Listen in English');
    phone.player.moveTo(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _tap(tester, 'Audio language');
    expect(phone.player.isPlaying, isFalse);
    expect(
      find.text('For first-aid audio only. The app stays in English.'),
      findsOneWidget,
    );
    await _tap(tester, 'Close');
    expect(find.text('Resume in English'), findsOneWidget);
    expect(phone.players, hasLength(1));
  });

  testWidgets('choosing Twi saves it and gets it ready without playing', (
    tester,
  ) async {
    final phone = await _open(tester);
    await _tap(tester, 'Listen in English');
    await _tap(tester, 'Audio language');
    expect(find.text('Selected'), findsOneWidget);
    await _tap(tester, 'Twi');
    expect(find.text('Coming soon'), findsNothing); // The sheet is closed.
    expect(phone.settings.code, 'tw');
    expect(phone.players.first.isDisposed, isTrue);
    expect(phone.player.path, 'burns_tw.mp3');
    expect(phone.player.isPlaying, isFalse);
    expect(find.text('Listen in Twi'), findsOneWidget);
  });

  testWidgets('the other four languages cannot be chosen', (tester) async {
    final phone = await _open(tester);
    await _tap(tester, 'Audio language');
    expect(find.text('Coming soon'), findsNWidgets(4));
    for (final name in ['Ga', 'Ewe', 'Dagbani', 'Hausa']) {
      await _tap(tester, name);
      expect(find.text('Coming soon'), findsNWidgets(4), reason: name);
    }
    expect(phone.settings.code, isNull);
  });

  testWidgets('without a Twi file, Play in English starts straight away', (
    tester,
  ) async {
    for (final (audio, unreadable) in [
      (const {'en': 'burns_en.mp3'}, const <String>{}),
      (_both, {'burns_tw.mp3'}), // Listed, but it will not open.
    ]) {
      final phone = await _open(
        tester,
        audio: audio,
        unreadable: unreadable,
        savedCode: 'tw',
      );
      expect(
        find.text('Twi audio is not available for this guide.'),
        findsOneWidget,
      );
      expect(find.text('Listen in Twi'), findsNothing);
      await _tap(tester, 'Play in English');
      expect(phone.player.path, 'burns_en.mp3');
      expect(phone.player.isPlaying, isTrue);
      expect(find.text('Pause'), findsOneWidget);
      expect(phone.settings.code, 'en');
    }
  });

  testWidgets('an English file that will not open leaves no dead button', (
    tester,
  ) async {
    await _open(tester, unreadable: {'burns_en.mp3'});
    expect(
      find.text('English audio is not available for this guide.'),
      findsOneWidget,
    );
    expect(find.text('Listen in English'), findsNothing);
    expect(find.text('Play in English'), findsNothing);
  });

  testWidgets('leaving the guide stops the audio', (tester) async {
    final phone = await _open(tester);
    await _tap(tester, 'Listen in English');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(phone.player.isDisposed, isTrue);
  });

  testWidgets('scrolling down to the steps does not stop the audio', (
    tester,
  ) async {
    final phone = await _open(tester, stepCount: 20);
    await _tap(tester, 'Listen in English');
    await tester.drag(find.text('Pause'), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(phone.player.isDisposed, isFalse);
    expect(phone.player.isPlaying, isTrue);
  });

  testWidgets('with no connection it names only what can play', (tester) async {
    await _open(tester);
    expect(find.textContaining('No internet'), findsNothing);
    await _open(tester, isConnected: false);
    expect(
      find.text('No internet. English and Twi audio still play.'),
      findsOneWidget,
    );
    await _open(
      tester,
      isConnected: false,
      audio: const {'en': 'burns_en.mp3'},
    );
    expect(
      find.text('No internet. English audio still plays.'),
      findsOneWidget,
    );
  });

  testWidgets('every guide has the warning, then audio, then the steps', (
    tester,
  ) async {
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final warning = find.textContaining('Get medical help', findRichText: true);
    for (final kind in KnowledgeKind.values) {
      await _open(tester, kind: kind);
      final audio = top(find.byType(AudioPanel));
      expect(top(warning), lessThan(audio), reason: '$kind');
      expect(audio, lessThan(top(find.text('Press'))), reason: '$kind');
    }
  });

  test('a choice is not undone by a slow read of the saved one', () async {
    final slow = Completer<void>();
    final settings = FakeSettingsRepository('tw')..delay = slow.future;
    final container = ProviderContainer.test(
      overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
    );
    container
        .read(audioLanguageProvider.notifier)
        .choose(AudioLanguage.english);
    slow.complete();
    await pumpEventQueue();
    expect(container.read(audioLanguageProvider), AudioLanguage.english);
  });

  testWidgets('panel and picker fit a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();

    Future<void> check() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    Future<void> show(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
    }

    final phone = await _open(
      tester,
      isConnected: false,
      kind: KnowledgeKind.information,
    );
    await show('Listen in English');
    await check();
    await _tap(tester, 'Listen in English');
    phone.player.moveTo(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    await show('0:12 of 0:48');
    await check();
    await show('Audio language');
    await _tap(tester, 'Audio language');
    await check();
    await show('Hausa');
    await check();
    await _open(
      tester,
      audio: const {'en': 'burns_en.mp3'},
      kind: KnowledgeKind.information,
      savedCode: 'tw',
    );
    await show('Play in English');
    await check();
    await _open(tester, audio: const {}, kind: KnowledgeKind.information);
    await show('Audio coming soon. Follow the steps below.');
    await check();
    semantics.dispose();
  });
}
