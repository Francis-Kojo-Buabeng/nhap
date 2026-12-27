import 'package:flutter/material.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/secondary_text.dart';

/// Tells a person who is offline how old a record is. Every cached record needs
/// one.
class LastUpdatedLabel extends StatelessWidget {
  const LastUpdatedLabel(this.updatedAt, {super.key});

  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) =>
      SecondaryText('Last updated ${shortDate(context, updatedAt)}');
}
