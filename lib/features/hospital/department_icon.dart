import 'package:flutter/material.dart';

/// The icon for a department's `iconKey` in assets/data/departments.json.
IconData departmentIcon(String iconKey) => switch (iconKey) {
  'stethoscope' => Icons.person_outline,
  'emergency' => Icons.emergency_outlined,
  'maternity' => Icons.pregnant_woman,
  'child' => Icons.child_care,
  'eye' => Icons.visibility_outlined,
  'ribbon' => Icons.volunteer_activism_outlined,
  'tooth' => Icons.sentiment_satisfied_outlined,
  'pill' => Icons.medication_outlined,
  'flask' => Icons.science_outlined,
  'surgery' => Icons.healing_outlined,
  'incubator' => Icons.crib_outlined,
  'bed' => Icons.bed_outlined,
  _ => Icons.local_hospital_outlined,
};
