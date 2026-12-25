import 'package:flutter/material.dart';

/// All brand and semantic colours for NHAP.
/// The designs in docs/design/ are the source of truth; these values match them.
/// Define once here — never use hex literals anywhere else.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0B8468); // NHAP Emerald
  static const Color primaryTint = Color(0xFFE2F2EC); // soft tint

  // ── Semantic status ────────────────────────────────────────────────────────
  static const Color onDuty = Color(0xFF15803D); // open / on duty (green)
  static const Color sos = Color(0xFFB91C1C); // SOS / closed / alert (red)
  static const Color pending = Color(
    0xFF92400E,
  ); // pending / cost notice (amber)
  static const Color scheduled = Color(0xFF1D4ED8); // scheduled / info (blue)

  // ── Neutral ────────────────────────────────────────────────────────────────
  static const Color secondary = Color(0xFF475569); // off-duty, secondary text
  static const Color inputOutline = Color(0xFF94A3B8);

  // ── Surface & ink ─────────────────────────────────────────────────────────
  static const Color ink = Color(0xFF0F172A); // primary text
  static const Color page = Color(0xFFF1F5F4); // page background
  static const Color card = Color(0xFFFFFFFF); // elevated cards
}
