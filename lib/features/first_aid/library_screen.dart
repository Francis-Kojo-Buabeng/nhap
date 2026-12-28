import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/first_aid/guide_audio.dart';
import 'package:nhap/features/sos/emergency_providers.dart';

/// Every first-aid guide, most urgent first. Works with no internet.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(guidesProvider).value ?? const <KnowledgePack>[];
    final hasAudio = guides.isNotEmpty && guides.every(hasRecording);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: 'First-aid guides',
              subtitle: hasAudio
                  ? 'Saved on this phone, with audio'
                  : 'Saved on this phone',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                children: [
                  ..._section(
                    'Emergency steps',
                    guides,
                    KnowledgeKind.emergency,
                  ),
                  ..._section(
                    'Health information',
                    guides,
                    KnowledgeKind.information,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    String heading,
    List<KnowledgePack> guides,
    KnowledgeKind kind,
  ) {
    final ofKind = guides.where((guide) => guide.kind == kind).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (ofKind.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: SectionHeading(heading),
      ),
      for (final guide in ofKind) _GuideRow(guide),
    ];
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow(this.guide);

  final KnowledgePack guide;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.guide(guide.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                guide.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              Text(
                guide.summary,
                style: const TextStyle(color: AppColors.secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
