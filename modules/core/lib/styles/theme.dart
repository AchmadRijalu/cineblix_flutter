import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

/// App theme built from the design tokens; Poppins for every text style.
ThemeData appTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: brightness,
    primary: primaryColor,
    error: redColor,
    surface: isDark ? darkBackgroundColor : lightBackgroundColor,
    onSurface: isDark ? whiteColor : blackColor,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ),
  );
}
