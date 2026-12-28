import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/features/home/doctor_card.dart';
import 'package:nhap/features/home/doctor_providers.dart';
import 'package:nhap/features/home/facility_card.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/location_choice.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';
import 'package:nhap/features/sos/sos_screen.dart';

const _maxHospitals = 5;
const _sides = EdgeInsets.symmetric(horizontal: 20);

/// "Good morning", from the hour of the day.
String greeting(int hour) => switch (hour) {
  < 12 => 'Good morning',
  < 17 => 'Good afternoon',
  _ => 'Good evening',
};

/// Never waits for sign-in or the network: the hospitals are bundled.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listed = ref.watch(listedFacilitiesProvider);
    final hospitals = listed.value ?? const <ListedFacility>[];
    final doctors =
        ref.watch(nearbyDoctorsProvider).value ?? const <Clinician>[];
    final updatedAt = oldestUpdate(hospitals);
    final isOffline = ref.watch(isConnectedProvider).value == false;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const Padding(padding: _sides, child: _Header()),
          if (isOffline) _OfflineNotice(updatedAt),
          const _SearchBar(),
          const _EmergencyBanner(),
          const _QuickActions(),
          const _HospitalsHeading(),
          const Padding(padding: _sides, child: LocationChoice()),
          if (listed.hasError)
            Padding(
              padding: _sides,
              child: FilledButton(
                onPressed: () => ref.invalidate(facilitiesProvider),
                child: const Text('We could not load the hospitals. Try again'),
              ),
            ),
          _SidewaysRow([
            for (final item in hospitals.take(_maxHospitals))
              FacilityCard(item),
          ]),
          if (doctors.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: SectionHeading('Doctors near you'),
            ),
            _SidewaysRow([
              for (final doctor in doctors)
                SizedBox(width: 220, child: DoctorCard(doctor)),
            ]),
          ],
          const _ForumLink(),
          if (updatedAt != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: LastUpdatedLabel(updatedAt),
            ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hour = ref.watch(ghanaTimeProvider.select((now) => now.hour));
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  greeting(hour),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Text(
                'Browsing as guest',
                style: TextStyle(color: AppColors.secondary),
              ),
            ],
          ),
        ),
        RoundIconButton(
          icon: Icons.person_outline,
          label: 'Sign in',
          background: AppColors.card,
          foreground: AppColors.ink,
          onPressed: () => unawaited(context.push(AppRoutes.signIn)),
        ),
      ],
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice(this.updatedAt);

  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final saved = switch (updatedAt) {
      final date? =>
        ' Showing information last updated ${shortDate(context, date)}.',
      null => '',
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pendingTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'No internet.$saved Calls still work.',
        style: const TextStyle(
          color: AppColors.pending,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Looks like a search box, and opens the search screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) => _TapBox(
    color: AppColors.card,
    radius: 26,
    onTap: () => unawaited(context.push(AppRoutes.search)),
    child: const Row(
      spacing: 12,
      children: [
        Icon(Icons.search, size: 22, color: AppColors.secondary),
        Expanded(
          child: Text(
            'Search hospitals and doctors',
            style: TextStyle(color: AppColors.secondary),
          ),
        ),
      ],
    ),
  );
}

class _EmergencyBanner extends ConsumerWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(nearbyOriginProvider);
    final nearest = ref.watch(nearestEmergencyUnitsProvider).value?.firstOrNull;
    return _TapBox(
      color: AppColors.sos,
      radius: 24,
      onTap: () => openSos(context, ref),
      child: Row(
        spacing: 16,
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.card,
            child: Icon(Icons.phone, size: 26, color: AppColors.sos),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency help',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.card,
                  ),
                ),
                Text(
                  _detail(origin, nearest),
                  style: const TextStyle(color: AppColors.card),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _detail(NearbyOrigin origin, RankedFacility? nearest) {
    if (nearest == null) return 'Call for help or find a hospital';
    final name = nearest.facility.name;
    // The middle of a district is good for the order, not for a distance.
    if (origin.district case final district?) {
      return '$name is the nearest to $district';
    }
    final distance = formatDistance(nearest.distanceKm);
    return origin.isLastKnown
        ? '$name is $distance from your last known location'
        : '$name is $distance away';
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  static const _actions = [
    (Icons.local_hospital_outlined, 'Hospitals', AppRoutes.hospitals),
    (Icons.calendar_today_outlined, 'Book', AppRoutes.book),
    (Icons.chat_bubble_outline, 'Doctor chat', AppRoutes.doctorChat),
    (Icons.menu_book_outlined, 'First aid', AppRoutes.homeGuides),
  ];

  @override
  Widget build(BuildContext context) {
    // Four in a row, or two when large text would break the words.
    final isLargeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 0),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          runSpacing: 12,
          children: [
            for (final (icon, label, route) in _actions)
              SizedBox(
                width: constraints.maxWidth / (isLargeText ? 2 : 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => unawaited(context.push(route)),
                  child: Column(
                    spacing: 8,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(icon, size: 28, color: AppColors.primary),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HospitalsHeading extends ConsumerWidget {
  const _HospitalsHeading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(nearbyOriginProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 2),
      child: Row(
        children: [
          Expanded(
            child: SectionHeading(switch (origin) {
              NearbyOrigin(:final district?) => 'Around $district',
              NearbyOrigin(position: null) => 'Hospitals',
              NearbyOrigin(isLastKnown: true) =>
                'Near your last known location',
              _ => 'Near you',
            }),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: AppColors.primaryText,
              textStyle: const TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => unawaited(context.push(AppRoutes.hospitals)),
            child: const Text('See all', semanticsLabel: 'See all hospitals'),
          ),
        ],
      ),
    );
  }
}

/// Cards that scroll sideways, all as tall as the tallest one.
class _SidewaysRow extends StatelessWidget {
  const _SidewaysRow(this.cards);

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: _sides,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: cards,
      ),
    ),
  );
}

class _ForumLink extends StatelessWidget {
  const _ForumLink();

  @override
  Widget build(BuildContext context) => _TapBox(
    color: AppColors.primaryTint,
    radius: 18,
    onTap: () => unawaited(context.push(AppRoutes.forum)),
    child: const Row(
      spacing: 12,
      children: [
        Icon(Icons.chat_bubble_outline, size: 24),
        Expanded(
          child: Text(
            'Community forum',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Icon(Icons.chevron_right, size: 20),
      ],
    ),
  );
}

/// A full-width rounded box that can be tapped.
class _TapBox extends StatelessWidget {
  const _TapBox({
    required this.color,
    required this.radius,
    required this.onTap,
    required this.child,
  });

  final Color color;
  final double radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: child,
        ),
      ),
    ),
  );
}
