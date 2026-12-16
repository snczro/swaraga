import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Header seragam untuk empat tab utama (Beranda, Belajar, Arsip, Profil).
///
/// Nama halaman sudah tampil di bottom navigation, jadi header cukup membawa
/// identitas brand supaya konten bisa langsung mulai dan semua tab konsisten.
class SwaragaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SwaragaAppBar({super.key, this.actions});

  /// Tombol opsional di sisi kanan (mis. notifikasi/pengaturan).
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 24,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo_swaraga.png',
            width: 28,
            height: 28,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox(width: 28, height: 28),
          ),
          const SizedBox(width: 10),
          const Text(
            'SWARAGA',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.line),
      ),
    );
  }
}