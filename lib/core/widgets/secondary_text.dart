import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// Small grey text for details under a title.
class SecondaryText extends StatelessWidget {
  const SecondaryText(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.secondary),
  );
}
