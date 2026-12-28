import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/hospital/about_tab.dart';
import 'package:nhap/features/hospital/doctors_tab.dart';
import 'package:nhap/features/hospital/services_tab.dart';
import 'package:nhap/features/nearby/facility_photo.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

enum _Tab { services, doctors, about }

/// One hospital. The top part and the About tab are bundled, so calling the
/// desk works on a first launch with no internet.
class HospitalScreen extends ConsumerWidget {
  const HospitalScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listed = ref.watch(listedFacilitiesProvider);
    final items = listed.value;
    final item = items?.where((i) => i.facility.id == facilityId).firstOrNull;
    if (item != null) return Scaffold(body: _Hospital(item));
    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(title: 'Hospital'),
          Expanded(
            child: Center(
              child: listed.hasError
                  ? FilledButton(
                      onPressed: () => ref.invalidate(facilitiesProvider),
                      child: const Text(
                        'We could not load the hospital. Try again',
                      ),
                    )
                  : items == null
                  ? const CircularProgressIndicator()
                  : const Text('This hospital is not saved on this phone.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hospital extends StatefulWidget {
  const _Hospital(this.item);

  final ListedFacility item;

  @override
  State<_Hospital> createState() => _HospitalState();
}

class _HospitalState extends State<_Hospital> {
  var _tab = _Tab.services;

  @override
  Widget build(BuildContext context) {
    final facility = widget.item.facility;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  FacilityPhoto(
                    facility.photoUrl,
                    width: double.infinity,
                    height: 160,
                  ),
                  Positioned(
                    left: 16,
                    top: 12,
                    child: RoundIconButton(
                      icon: Icons.chevron_left,
                      label: 'Back',
                      background: AppColors.card,
                      foreground: AppColors.ink,
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        facility.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      '${levelName(facility.level)}, ${placeAndNhis(widget.item)}',
                      style: const TextStyle(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              _Contacts(facility),
              _TabBar(
                tab: _tab,
                onPick: (tab) => setState(() => _tab = tab),
                onBook: () =>
                    unawaited(context.push(AppRoutes.bookAt(facility.id))),
              ),
              switch (_tab) {
                _Tab.services => ServicesTab(facility),
                _Tab.doctors => DoctorsTab(facility),
                _Tab.about => AboutTab(facility),
              },
            ],
          ),
        ),
        if (_tab == _Tab.doctors) DoctorsTabButtons(facility.id),
      ],
    );
  }
}

class _Contacts extends ConsumerWidget {
  const _Contacts(this.facility);

  final Facility facility;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Contact(
          icon: Icons.phone_outlined,
          label: 'Call desk',
          isMain: true,
          onTap: () => callNumber(context, ref, facility.deskPhone),
        ),
        if (facility.whatsappPhone.isNotEmpty)
          _Contact(
            icon: Icons.chat_bubble_outline,
            label: 'WhatsApp',
            onTap: () => openWhatsApp(context, ref, facility.whatsappPhone),
          ),
        _Contact(
          icon: Icons.near_me_outlined,
          label: 'Directions',
          onTap: () => openDirections(
            context,
            ref,
            Coordinates(
              latitude: facility.latitude,
              longitude: facility.longitude,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isMain = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isMain;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        spacing: 6,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: isMain ? AppColors.primary : AppColors.primaryTint,
            foregroundColor: isMain ? AppColors.card : AppColors.primary,
            child: Icon(icon),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tab,
    required this.onPick,
    required this.onBook,
  });

  final _Tab tab;
  final ValueChanged<_Tab> onPick;

  /// Booking has its own screens, so this one opens them.
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.segmentTrack,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        _button('Services', _Tab.services),
        _button('Doctors', _Tab.doctors),
        _button('Book', null),
        _button('About', _Tab.about),
      ],
    ),
  );

  Widget _button(String label, _Tab? opens) {
    final isSelected = opens == tab;
    return Expanded(
      child: Semantics(
        selected: isSelected,
        child: TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            backgroundColor: isSelected ? AppColors.card : null,
            foregroundColor: isSelected ? AppColors.ink : AppColors.secondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          onPressed: () => opens == null ? onBook() : onPick(opens),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
