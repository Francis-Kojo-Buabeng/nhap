import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/sos/emergency_providers.dart';
import 'package:nhap/features/sos/match_guides.dart';

/// Short names for the guides people need fastest, in the order shown.
const _chips = {
  'heavy_bleeding': 'Bleeding',
  'choking': 'Choking',
  'labour_has_started': 'Labour',
  'child_with_fever': 'Child fever',
  'snake_bite_or_poisoning': 'Bite or poison',
};

/// Two ways to a first-aid guide: tap a category, or describe what happened.
class GuideFinder extends ConsumerStatefulWidget {
  const GuideFinder({super.key});

  @override
  ConsumerState<GuideFinder> createState() => _GuideFinderState();
}

class _GuideFinderState extends ConsumerState<GuideFinder> {
  // Health information, so it lives only here. Never save, send or log it.
  String _description = '';

  @override
  Widget build(BuildContext context) {
    final guides = ref.watch(guidesProvider).value ?? const <KnowledgePack>[];
    final byId = {for (final guide in guides) guide.id: guide};
    final matches = matchGuides(_description, guides);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'First-aid guides',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: id, value: name) in _chips.entries)
              if (byId.containsKey(id))
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.page,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => _open(id),
                  child: Text(name),
                ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (text) => setState(() => _description = text),
          textInputAction: TextInputAction.done,
          // Stops the keyboard from learning or suggesting these words.
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          // Leaves room above the keyboard for the suggested guides.
          scrollPadding: const EdgeInsets.only(top: 20, bottom: 140),
          decoration: const InputDecoration(
            labelText: 'Describe the emergency',
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final guide in matches)
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => _open(guide.id),
                  child: Text('Open guide: ${guide.title}'),
                ),
              if (matches.isEmpty && _description.trim().length > 3)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Text(_noMatch(ref.watch(ambulanceNumberProvider))),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _noMatch(String? ambulance) => ambulance == null
      ? 'No matching guide. Call for help if it is serious.'
      : 'No matching guide. Call $ambulance if it is serious.';

  void _open(String guideId) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.push(AppRoutes.guide(guideId));
  }
}
