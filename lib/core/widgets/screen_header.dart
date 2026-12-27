import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/secondary_text.dart';

/// Back button, title and a small line under it. Not an [AppBar], because that
/// cuts off a long title when the person uses large text.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 16, 12),
      child: Row(
        spacing: 10,
        children: [
          RoundIconButton(
            icon: Icons.chevron_left,
            label: 'Back',
            background: AppColors.card,
            foreground: AppColors.ink,
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (subtitle case final subtitle?) SecondaryText(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
