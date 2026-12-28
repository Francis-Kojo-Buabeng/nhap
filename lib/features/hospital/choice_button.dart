import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// One of several choices. The picked one is dark.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    required this.label,
    required this.isPicked,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final bool isPicked;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isPicked,
    child: FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        backgroundColor: isPicked ? AppColors.ink : AppColors.card,
        foregroundColor: isPicked ? AppColors.card : AppColors.ink,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 4,
        children: [
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (icon case final icon?) Icon(icon, size: 20),
        ],
      ),
    ),
  );
}
