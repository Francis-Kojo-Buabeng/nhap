import 'package:flutter/material.dart';

/// A 48dp round button with only an icon. [label] is what screen readers say.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    style: IconButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      fixedSize: const Size.square(48),
    ),
    tooltip: label,
    icon: Icon(icon),
    onPressed: onPressed,
  );
}
