import 'package:flutter/material.dart';

/// A coloured dot and a word, such as "Open". The word carries the meaning, so
/// it does not depend on seeing the colour.
class StatusText extends StatelessWidget {
  const StatusText(this.label, {required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    ],
  );
}
