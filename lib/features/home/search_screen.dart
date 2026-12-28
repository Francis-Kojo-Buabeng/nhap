import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/features/home/doctor_card.dart';
import 'package:nhap/features/home/doctor_providers.dart';
import 'package:nhap/features/home/facility_tile.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/search_facilities.dart';

/// Finds hospitals and doctors, under separate headings.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const _typingPause = Duration(milliseconds: 300);

  String _query = '';

  /// Follows [_query] once typing stops, because a doctor search can read from
  /// the server. Hospitals are on the phone, so they follow every letter.
  String _doctorQuery = '';
  Timer? _pause;

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  void _search(String text) {
    setState(() => _query = text.trim());
    _pause?.cancel();
    _pause = Timer(_typingPause, () => setState(() => _doctorQuery = _query));
  }

  @override
  Widget build(BuildContext context) {
    final hospitals = [
      for (final item
          in ref.watch(listedFacilitiesProvider).value ??
              const <ListedFacility>[])
        if (matchesFacility(item.facility, _query)) item,
    ];
    final search = ref.watch(doctorSearchProvider(_doctorQuery));
    final isSearching = search.isLoading || _doctorQuery != _query;
    final doctors = search.value ?? const <Clinician>[];
    final dates = [
      ?oldestUpdate(hospitals),
      for (final doctor in doctors) doctor.updatedAt,
    ]..sort();
    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(title: 'Search'),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: TextField(
                    onChanged: _search,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: 'Search hospitals and doctors',
                    ),
                  ),
                ),
                if (hospitals.isNotEmpty) const _Heading('Hospitals'),
                for (final item in hospitals) FacilityTile(item),
                if (doctors.isNotEmpty || search.hasError)
                  const _Heading('Doctors'),
                for (final doctor in doctors)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: DoctorCard(doctor),
                  ),
                if (search.hasError)
                  const _Message(
                    'Doctors are not saved on this phone yet, so we cannot '
                    'search them.',
                  )
                else if (hospitals.isEmpty && doctors.isEmpty && !isSearching)
                  const _Message(
                    'No hospital or doctor matches. Try another name, town or '
                    'department.',
                  ),
                if (dates.firstOrNull case final date?)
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

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
    child: SectionHeading(text),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    child: Text(text),
  );
}
