import 'package:flutter/material.dart';
import 'package:nhap/core/widgets/section_heading.dart';

/// A [SectionHeading] with the spacing of the booking screens.
class BookingHeading extends StatelessWidget {
  const BookingHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
    child: SectionHeading(text),
  );
}
