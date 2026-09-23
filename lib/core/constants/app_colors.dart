import 'package:flutter/material.dart';

// ============================================================
// Design System — PT LiF Manajemen Investasi (sumber: lif-investasi.co.id,
// lihat sekuritas-infra/DESIGN_LIF.md). Biru LiF untuk tombol/eyebrow/NAB,
// oranye (titik "i" di logo) untuk CTA & label kategori, navy untuk
// splash/header gelap. Nama field dipertahankan agar seluruh screen ikut berubah.
// ============================================================

class AppColors {
  AppColors._();

  // Brand primary — biru LiF
  static const primary = Color(0xFF1D5191);
  static const primaryDark = Color(0xFF1A4882); // pressed
  static const primaryLight = Color(0xFF4A73A7);
  static const primarySoft = Color(0xFFD1DCE9);

  // Accent — oranye LiF (CTA "Buka Rekening", label kategori)
  static const accent = Color(0xFFE8762E);
  static const accentHover = Color(0xFFEA8342);
  static const accentLight = Color(0xFFEC9157);

  // "Premium" accent — oranye
  static const gold = Color(0xFFE8762E);
  static const goldLight = Color(0xFFFBE3D3);

  // Secondary — oranye (ColorScheme.secondary)
  static const secondary = Color(0xFFE8762E);

  // Backgrounds
  static const background = Color(0xFFF9FAFB);
  static const surface = Color(0xFFF9FAFB);
  static const surfaceVariant = Color(0xFFF3F4F6);
  static const simulation = Color(0xFFEBF5FF); // latar hasil simulasi

  // Dark sections (splash/header gelap) — navy footer LiF
  static const navy = Color(0xFF0B203A);
  static const darkBg = Color(0xFF0B203A);
  static const darkBg2 = Color(0xFF13305A);
  static const darkSurface = Color(0xFF1D5191);

  // Status
  static const error = Color(0xFFD21818);
  static const success = Color(0xFF39A117);
  static const warning = Color(0xFFFCCD69);

  // NAB naik / turun
  static const navUp = Color(0xFF39A117);
  static const navDown = Color(0xFFD21818);

  // Text — hitam judul, abu body
  static const textPrimary = Color(0xFF000000);
  static const textSecondary = Color(0xFF6B7280);
  static const textNav = Color(0xFF374151);
  static const textHint = Color(0xFF9CA3AF);

  // UI elements
  static const divider = Color(0xFFE5E7EB);
  static const cardShadow = Color(0x14111827);
  static const overlay = Color(0x80000000);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  // Badge colors
  static const badgeWarning = Color(0xFFFEF3D2);
  static const badgeWarningText = Color(0xFF8A5A00);
  static const badgeError = Color(0xFFFDE8E8);
  static const badgeErrorText = Color(0xFFD21818);
  static const badgeSuccess = Color(0xFFE7F5E1);
  static const badgeSuccessText = Color(0xFF2E7F12);
  static const badgeInfo = Color(0xFFEBF5FF);
  static const badgeInfoText = Color(0xFF1D5191);

  // Gradient stops — navy -> biru LiF
  static const gradientStart = Color(0xFF0B203A);
  static const gradientMid = Color(0xFF13305A);
  static const gradientEnd = Color(0xFF1D5191);

  // Bottom nav
  static const navUnselected = Color(0xFF9CA3AF);
  static const navSelected = Color(0xFF1D5191);

  // Glassmorphism
  static const glassWhite = Color(0x1AFFFFFF);
  static const glassBorder = Color(0x1AFFFFFF);
}
