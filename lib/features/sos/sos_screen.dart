import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/nearest_facilities_view.dart';
import 'package:nhap/features/sos/call_buttons.dart';
import 'package:nhap/features/sos/guide_finder.dart';

/// Everything here works with no internet, and the call buttons never wait for
/// the network or a position.
class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(),
                  SizedBox(height: 10),
                  CallButtons(),
                  SizedBox(height: 12),
                  NearestFacilitiesView(),
                ],
              ),
            ),
          ),
          // Fills what is left, so the white panel always reaches the bottom.
          SliverFillRemaining(
            hasScrollBody: false,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: GuideFinder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Emergency',
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        DecoratedBox(
          decoration: const ShapeDecoration(
            color: AppColors.onDutyTint,
            shape: StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Text(
              'Works offline',
              style: text.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.onDutyText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
