import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/hospital/shift_text.dart';

/// Loads a hospital's staff and shifts, then shows [builder].
class RosterLoader extends ConsumerWidget {
  const RosterLoader({
    required this.facilityId,
    required this.days,
    required this.builder,
    super.key,
  });

  final String facilityId;

  /// The days to load. They may cross into a second month.
  final List<DateTime> days;
  final Widget Function(BuildContext context, HospitalRoster roster) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(
      hospitalRosterProvider((
        facilityId: facilityId,
        fromMonth: monthKeyOf(days.first),
        toMonth: monthKeyOf(days.last),
      )),
    );
    if (loaded.value case final roster?) {
      return roster.clinicians.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('No doctors are listed. Call the desk to ask.'),
            )
          : builder(context, roster);
    }
    return loaded.isLoading
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        : NotSavedCard(
            what: 'Doctors',
            onRetry: () => ref.invalidate(cliniciansProvider(facilityId)),
          );
  }
}

/// One clinician's shift on one day, as a coloured box.
class ShiftCell extends StatelessWidget {
  const ShiftCell({
    required this.guard,
    required this.clinician,
    required this.colleagues,
    required this.date,
    this.showsDate = false,
    this.isToday = false,
    super.key,
  });

  final RosterGuard guard;
  final Clinician clinician;

  /// Everyone in the same department, [clinician] included.
  final List<Clinician> colleagues;
  final DateTime date;
  final bool showsDate;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final (text, words, background, foreground) = _look();
    return Semantics(
      label: '${shortName(clinician)}, ${datesText([date])}, $words',
      excludeSemantics: true,
      child: Container(
        height: showsDate ? 46 : 40,
        padding: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(3),
          border: isToday ? Border.all(color: AppColors.ink, width: 2) : null,
        ),
        // Seven of these share a row, so large text is made to fit.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              if (showsDate)
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                text,
                style: TextStyle(
                  color: foreground,
                  fontSize: showsDate ? 12 : 13,
                  fontWeight: showsDate ? null : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The code, its words for a screen reader, and the two colours.
  (String, String, Color, Color) _look() {
    const red = (AppColors.sosTint, AppColors.sosText);
    const grey = (AppColors.disabledTint, AppColors.secondary);
    switch (guard.shiftOn(clinician.id, date)) {
      case UnpublishedShift():
        return ('–', 'roster not published yet', grey.$1, grey.$2);
      case UnknownShift():
        return ('?', 'shift not known', grey.$1, grey.$2);
      case KnownShift(:final code):
        // Not a ninth code. It marks a day off that leaves nobody on duty.
        if (code == ShiftCode.dayOff &&
            guard.check([for (final c in colleagues) c.id], date) ==
                DutyAnswer.noOneOnDuty) {
          return ('None', 'no doctor on duty', red.$1, red.$2);
        }
        final (background, foreground) = switch (code) {
          ShiftCode.wholeDay => (AppColors.onDutyTint, AppColors.onDutyText),
          ShiftCode.morning => (
            AppColors.scheduledTint,
            AppColors.scheduledText,
          ),
          ShiftCode.afternoon ||
          ShiftCode.leave => (AppColors.pendingTint, AppColors.pending),
          ShiftCode.night => (AppColors.ink, AppColors.card),
          ShiftCode.dayOff => grey,
          ShiftCode.holiday => red,
          ShiftCode.notAvailable => (AppColors.naTint, AppColors.naText),
        };
        return (code.wireValue, shiftName(code), background, foreground);
    }
  }
}

/// What each code means.
class ShiftKey extends StatelessWidget {
  const ShiftKey({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final code in ShiftCode.values) (code.wireValue, shiftName(code)),
      ('None:', 'no doctor on duty'),
      ('–', 'Not published yet'),
      ('?', 'Not known'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          runSpacing: 6,
          children: [
            for (final (code, words) in entries)
              SizedBox(
                width: constraints.maxWidth / 2,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$code ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: words),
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

/// The red "no doctor" box, and a note when some shifts are missing.
class DutyNotes extends ConsumerWidget {
  const DutyNotes({
    required this.departments,
    required this.guard,
    required this.days,
    super.key,
  });

  final Map<String, List<Clinician>> departments;
  final RosterGuard guard;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warnings = [
      for (final MapEntry(key: name, value: staff) in departments.entries)
        ?noDutyWarning(name, staff, days, guard),
    ];
    final shifts = [
      for (final staff in departments.values)
        for (final clinician in staff)
          for (final day in days) guard.shiftOn(clinician.id, day),
    ];
    final hasUnknown = shifts.any((shift) => shift is UnknownShift);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (warnings.isNotEmpty)
            _box(warnings.join('\n'), AppColors.sosTint, AppColors.sosText),
          if (shifts.any((shift) => shift is UnpublishedShift))
            _box(
              'Roster not published yet for some days. Call the hospital to '
              'check.',
              AppColors.pendingTint,
              AppColors.pending,
            ),
          if (hasUnknown) ...[
            _box(
              'Some shifts are not saved on this phone. Connect to the '
              'internet to load them.',
              AppColors.pendingTint,
              AppColors.pending,
            ),
            OutlinedButton(
              onPressed: () {
                ref
                  ..invalidate(guestSignInProvider)
                  ..invalidate(clinicianMonthProvider);
              },
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }

  static Widget _box(String text, Color background, Color foreground) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(color: foreground, fontWeight: FontWeight.w700),
        ),
      );
}
