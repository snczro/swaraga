import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/splash_screen.dart';

void main() {
  runApp(const SwaragaApp());
}

class SwaragaApp extends StatelessWidget {
  const SwaragaApp({super.key});

  @override
  Widget build(BuildContext context) {
   return MaterialApp(
      title: 'Swaraga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.bg,
        ),
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}