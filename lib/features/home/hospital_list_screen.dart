import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/features/home/facility_tile.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/location_choice.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/search_facilities.dart';

/// Every hospital, with a search box and an NHIS filter. Works offline.
class HospitalListScreen extends ConsumerStatefulWidget {
  const HospitalListScreen({super.key});

  @override
  ConsumerState<HospitalListScreen> createState() => _HospitalListScreenState();
}

class _HospitalListScreenState extends ConsumerState<HospitalListScreen> {
  String _query = '';
  bool _nhisOnly = false;

  @override
  Widget build(BuildContext context) {
    final listed = ref.watch(listedFacilitiesProvider);
    final origin = ref.watch(nearbyOriginProvider);
    final shown = [
      for (final item in listed.value ?? const <ListedFacility>[])
        if (matchesFacility(item.facility, _query) &&
            (!_nhisOnly || item.facility.nhisAccredited))
          item,
    ];
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: 'Find a hospital',
            subtitle: switch (origin) {
              NearbyOrigin(:final district?) => 'Nearest to $district first',
              NearbyOrigin(position: null) => 'Your location is not known',
              NearbyOrigin(isLastKnown: true) =>
                'Nearest to your last known location first',
              _ => 'Nearest first',
            },
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: TextField(
                    onChanged: (text) => setState(() => _query = text),
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: 'Search by name or town',
                    ),
                  ),
                ),
                CheckboxListTile(
                  value: _nhisOnly,
                  onChanged: (value) =>
                      setState(() => _nhisOnly = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  title: const Text(
                    'Accepts NHIS only',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: LocationChoice(),
                ),
                for (final item in shown) FacilityTile(item),
                if (shown.isEmpty && !listed.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      listed.hasError
                          ? 'We could not load the hospitals.'
                          : 'No hospital matches. Try another name or town.',
                    ),
                  ),
                if (oldestUpdate(shown) case final date?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: LastUpdatedLabel(date),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
