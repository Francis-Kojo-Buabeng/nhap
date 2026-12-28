import 'package:flutter/material.dart';

/// All brand and semantic colours for NHAP.
/// The designs in docs/design/ are the source of truth; these values match them.
/// Define once here — never use hex literals anywhere else.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0B8468); // NHAP Emerald
  static const Color primaryTint = Color(0xFFE2F2EC); // soft tint
  static const Color primaryText = Color(0xFF075E4A); // small text on the tint
  static const Color primaryTrack = Color(0xFFC5DDD5); // unfilled progress bar

  // ── Semantic status ────────────────────────────────────────────────────────
  static const Color onDuty = Color(0xFF15803D); // open / on duty (green)
  static const Color onDutyTint = Color(0xFFDCFCE7); // behind onDutyText
  static const Color onDutyText = Color(0xFF166534);
  static const Color sos = Color(0xFFB91C1C); // SOS / closed / alert (red)
  static const Color sosTint = Color(0xFFFEE2E2); // warning box, behind sosText
  static const Color sosText = Color(0xFF7F1D1D);
  static const Color pending = Color(
    0xFF92400E,
  ); // pending / cost notice (amber)
  static const Color pendingTint = Color(0xFFFEF3C7); // behind pending text
  static const Color scheduled = Color(0xFF1D4ED8); // scheduled / info (blue)
  static const Color scheduledTint = Color(0xFFDBEAFE); // morning shift
  static const Color scheduledText = Color(0xFF1E3A8A);
  static const Color naTint = Color(0xFFE2E8F0); // "not available" shift
  static const Color naText = Color(0xFF334155);

  // ── Neutral ────────────────────────────────────────────────────────────────
  static const Color secondary = Color(0xFF475569); // off-duty, secondary text
  static const Color inputOutline = Color(0xFF94A3B8);
  static const Color disabledTint = Color(0xFFF1F5F9); // not available yet
  static const Color disabledOutline = Color(0xFF64748B);

  // ── Surface & ink ─────────────────────────────────────────────────────────
  static const Color ink = Color(0xFF0F172A); // primary text
  static const Color page = Color(0xFFF1F5F4); // page background
  static const Color card = Color(0xFFFFFFFF); // elevated cards
  static const Color segmentTrack = Color(0xFFDDE7E4); // behind tabs
  static const Color mapLand = Color(0xFFDFE6E1); // same as the map tiles
}
