import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Backgrounds & Surfaces (Warm Lontar & Sandstone) ---
  static const Color bg = Color(0xFFFAF7F2);              // Ivory yang lebih netral, nyaman di mata
  static const Color surface = Color(0xFFF2ECE1);         // Sandstone hangat untuk kartu arsip & pelajaran
  static const Color surfaceElevated = Color(0xFFFFFDF9); // Kertas putih untuk modal & bottom sheet

  // --- Typography & Borders (Wayang Ink) ---
  static const Color ink = Color(0xFF1E1815);             // Espresso-charcoal, kontras lebih tajam
  static const Color muted = Color(0xFF6E6259);           // Abu hangat untuk metadata & caption
  static const Color line = Color(0xFFE2D8C8);            // Pembatas halus senada bg baru

  // --- Brand & Cultural Accents ---
  static const Color primary = Color(0xFF962D1E);         // Batik Sogan terracotta, lebih hidup
  static const Color primarySoft = Color(0x1F962D1E);     // 12% untuk chip aktif & ripple
  static const Color accent = Color(0xFFC8963E);          // Kuningan gamelan untuk ritme/highlight
  static const Color teal = Color(0xFF236B5B);            // Warna sekunder untuk tag provinsi/alam

  // --- Identity & Decorative ---
  static const Color logo = Color(0xFF1E1815);            // Disatukan dengan ink (atau 0xFF1B2A4A jika navy inti logo)
  static const Color pattern = Color(0x1A962D1E);         // ~10% agar motif batik tetap halus di balik teks

  // --- Dance Studio (Dark Mode Overlay) ---
  static const Color studioBg = Color(0xFF14110F);        // Hitam panggung untuk mode latihan video
  static const Color studioSurface = Color(0xFF241F1C);   // Kontrol gelap & track visualizer ketukan

  // --- Semantic ---
  static const Color error = Color(0xFFBA1A1A);
  static const Color success = Color(0xFF286E43);
}