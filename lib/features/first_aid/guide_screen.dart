import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/sos/emergency_providers.dart';

/// One first-aid guide. Works with no internet.
class GuideScreen extends ConsumerWidget {
  const GuideScreen({required this.guideId, super.key});

  final String guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(guidesProvider).value;
    final guide = guides?.where((g) => g.id == guideId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.page,
        title: Text(guide?.title ?? 'First-aid guide'),
      ),
      body: SafeArea(
        top: false,
        child: guide == null
            ? Center(
                child: guides == null
                    ? const CircularProgressIndicator()
                    : const Text('This guide is not available.'),
              )
            : _Guide(guide),
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide(this.guide);

  final KnowledgePack guide;

  @override
  Widget build(BuildContext context) {
    final isEmergency = guide.kind == KnowledgeKind.emergency;
    final warning = _WarningBox(guide.warningText);
    final small = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.secondary);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        Text(guide.category.wireValue, style: small),
        const SizedBox(height: 10),
        if (isEmergency) warning,
        for (final (index, step) in guide.steps.indexed)
          _StepCard(number: index + 1, step: step),
        if (!isEmergency) warning,
        Text(
          'Last updated ${MaterialLocalizations.of(context).formatShortDate(guide.updatedAt.toLocal())}',
          style: small,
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
