import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/first_aid/audio_panel.dart';
import 'package:nhap/features/first_aid/guide_audio.dart';
import 'package:nhap/features/sos/emergency_providers.dart';
import 'package:nhap/features/sos/sos_screen.dart';

/// One first-aid guide. Works with no internet.
class GuideScreen extends ConsumerWidget {
  const GuideScreen({required this.guideId, super.key});

  final String guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(guidesProvider).value;
    final guide = guides?.where((g) => g.id == guideId).firstOrNull;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: guide?.title ?? 'First-aid guide',
              subtitle: guide?.category.wireValue,
            ),
            Expanded(
              child: guide == null
                  ? Center(
                      child: guides == null
                          ? const CircularProgressIndicator()
                          : const Text('This guide is not available.'),
                    )
                  : _Guide(guide),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _showNearest(context, ref),
                  child: const Text('Find the nearest hospital'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNearest(BuildContext context, WidgetRef ref) {
    final scroll = ref.read(sosScrollProvider);
    if (scroll.hasClients) scroll.jumpTo(0);
    context.go(AppRoutes.sos);
  }
}

class _Guide extends StatelessWidget {
  const _Guide(this.guide);

  final KnowledgePack guide;

  @override
  Widget build(BuildContext context) {
    final isEmergency = guide.kind == KnowledgeKind.emergency;
    final warning = _WarningBox(guide.warningText);
    const sides = EdgeInsets.symmetric(horizontal: 16);
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      children: [
        if (isEmergency) Padding(padding: sides, child: warning),
        if (hasRecording(guide)) ...[
          AudioPanel(guide),
          const SizedBox(height: 8),
        ],
        Padding(
          padding: sides,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, step) in guide.steps.indexed)
                _StepCard(number: index + 1, step: step),
              if (!isEmergency) warning,
              _Sources(guide.sources),
              const SizedBox(height: 8),
              LastUpdatedLabel(guide.updatedAt),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the advice comes from. Each opens in the browser, if there is internet.
class _Sources extends ConsumerWidget {
  const _Sources(this.sources);

  final List<GuideSource> sources;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sources.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const SectionHeading('Sources'),
        for (final source in sources)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              foregroundColor: AppColors.secondary,
            ),
            onPressed: () => openWebPage(context, ref, source.url),
            child: Text(
              source.name,
              style: const TextStyle(decoration: TextDecoration.underline),
            ),
          ),
      ],
    );
  }
}

/// When to get medical help, with a call button.
class _WarningBox extends ConsumerWidget {
  const _WarningBox(this.text);

  final String text;

  static const _lead = 'Get medical help';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ambulance = ref.watch(ambulanceNumberProvider);
    final hasLead = text.startsWith(_lead);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.sosTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text.rich(
            TextSpan(
              children: [
                if (hasLead)
                  const TextSpan(
                    text: _lead,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                TextSpan(text: hasLead ? text.substring(_lead.length) : text),
              ],
            ),
            style: const TextStyle(color: AppColors.sosText),
          ),
          if (ambulance != null)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.sos,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => callNumber(context, ref, ambulance),
              icon: const Icon(Icons.phone, size: 20),
              label: Text('Call $ambulance'),
            ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.step});

  final int number;
  final GuideStep step;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Text(
              '$number',
              style: const TextStyle(
                fontFamily: 'Archivo',
                fontWeight: FontWeight.w800,
                fontSize: 28,
                color: AppColors.primary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  Text(step.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
