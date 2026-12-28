import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/core/widgets/sheet_header.dart';
import 'package:nhap/domain/models/audio_language.dart';

/// Asks for a language. Null if the person closes it without choosing.
Future<AudioLanguage?> showAudioLanguageSheet(
  BuildContext context, {
  required AudioLanguage selected,
}) => showModalBottomSheet<AudioLanguage>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: AppColors.card,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          const SheetHeader('Audio language'),
          const SecondaryText(
            'For first-aid audio only. The app stays in English.',
          ),
          for (final language in AudioLanguage.values)
            _LanguageRow(language, isSelected: language == selected),
        ],
      ),
    ),
  ),
);

class _LanguageRow extends StatelessWidget {
  const _LanguageRow(this.language, {required this.isSelected});

  final AudioLanguage language;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isAvailable = language.isAvailable;
    final button = TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        backgroundColor: isSelected ? AppColors.primaryTint : AppColors.card,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.disabledTint,
        disabledForegroundColor: AppColors.secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: switch ((isAvailable, isSelected)) {
          (false, _) => BorderSide.none, // Dashed, drawn below.
          (_, true) => const BorderSide(color: AppColors.primary, width: 2),
          _ => const BorderSide(color: AppColors.inputOutline),
        },
        textStyle: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontSize: 17),
      ),
      onPressed: isAvailable ? () => Navigator.pop(context, language) : null,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              language.label,
              style: TextStyle(
                fontWeight: isAvailable ? FontWeight.w700 : null,
              ),
            ),
            if (isSelected)
              const Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(Icons.check, size: 18, color: AppColors.primaryText),
                  Flexible(
                    child: Text(
                      'Selected',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            if (!isAvailable)
              const Text('Coming soon', style: TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
    if (isAvailable) return button;
    return CustomPaint(foregroundPainter: const _DashedBorder(), child: button);
  }
}

/// Flutter has no dashed border of its own.
class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(16),
        ),
      );
    final paint = Paint()
      ..color = AppColors.disabledOutline
      ..style = PaintingStyle.stroke;
    for (final line in outline.computeMetrics()) {
      for (var start = 0.0; start < line.length; start += 6) {
        canvas.drawPath(line.extractPath(start, start + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => false;
}
