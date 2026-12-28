import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/nearest_facilities_view.dart';
import 'package:nhap/features/sos/call_buttons.dart';
import 'package:nhap/features/sos/guide_finder.dart';
import 'package:nhap/features/sos/map_preview.dart';

/// Lets another screen send the person to the top of SOS, where the nearest
/// hospitals are. The tab otherwise keeps the place they had scrolled to.
final sosScrollProvider = Provider<ScrollController>((ref) {
  final controller = ScrollController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// Opens the SOS tab at the top.
void openSos(BuildContext context, WidgetRef ref) {
  final scroll = ref.read(sosScrollProvider);
  if (scroll.hasClients) scroll.jumpTo(0);
  context.go(AppRoutes.sos);
}

/// Everything here works with no internet, and the call buttons never wait for
/// the network or a position.
class SosScreen extends ConsumerWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        controller: ref.watch(sosScrollProvider),
        slivers: const [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_Header(), SizedBox(height: 10), CallButtons()],
              ),
            ),
          ),
          // Fills what is left, so the white panel always reaches the bottom.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: MapPreview.height,
                  child: MapPreview(),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: MapPreview.height - MapPreview.covered,
                  ),
                  child: _Panel(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NearestFacilitiesView(),
          SizedBox(height: 16),
          GuideFinder(),
        ],
      ),
    ),
  );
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
