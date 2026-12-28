import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// A white card with a bold title, grey details and something at the end.
class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    this.details,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String title;
  final String? details;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (details case final details?)
                    Text(
                      details,
                      style: const TextStyle(color: AppColors.secondary),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}
