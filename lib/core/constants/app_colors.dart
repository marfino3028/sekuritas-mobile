import 'package:flutter/material.dart';

// ============================================================
// Design System — HamzTech Manajer Investasi (Demo) (sumber: hamztech.my.id,
// warna merek hamztech.my.id). Biru untuk tombol/eyebrow/NAB,
// oranye (titik "i" di logo) untuk CTA & label kategori, navy untuk
// splash/header gelap. Nama field dipertahankan agar seluruh screen ikut berubah.
// ============================================================

class AppColors {
  AppColors._();

  // Brand primary — biru merek
  static const primary = Color(0xFF1673FF);
  static const primaryDark = Color(0xFF0F5FD9); // pressed
  static const primaryLight = Color(0xFF6FA6FF);
  static const primarySoft = Color(0xFFCFE1FF);

  // Accent — oranye merek (CTA "Buka Rekening", label kategori)
  static const accent = Color(0xFFFF6A00);
  static const accentHover = Color(0xFFFF8526);
  static const accentLight = Color(0xFFFF9F52);

  // "Premium" accent — oranye
  static const gold = Color(0xFFFF6A00);
  static const goldLight = Color(0xFFFFF1E6);

  // Secondary — oranye (ColorScheme.secondary)
  static const secondary = Color(0xFFFF6A00);

  // Backgrounds
  static const background = Color(0xFFF9FAFB);
  static const surface = Color(0xFFF9FAFB);
  static const surfaceVariant = Color(0xFFF3F4F6);
  static const simulation = Color(0xFFEBF5FF); // latar hasil simulasi

  // Dark sections (splash/header gelap) — navy footer merek
  static const navy = Color(0xFF071A3D);
  static const darkBg = Color(0xFF071A3D);
  static const darkBg2 = Color(0xFF0B3D91);
  static const darkSurface = Color(0xFF1673FF);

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
  static const badgeInfoText = Color(0xFF1673FF);

  // Gradient stops — navy -> biru merek
  static const gradientStart = Color(0xFF071A3D);
  static const gradientMid = Color(0xFF0B3D91);
  static const gradientEnd = Color(0xFF1673FF);

  // Bottom nav
  static const navUnselected = Color(0xFF9CA3AF);
  static const navSelected = Color(0xFF1673FF);

  // Glassmorphism
  static const glassWhite = Color(0x1AFFFFFF);
  static const glassBorder = Color(0x1AFFFFFF);
}
