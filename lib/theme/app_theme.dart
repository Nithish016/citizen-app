import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgPrimary = Color(0xFF07111F);
  static const Color bgSurface = Color(0xFF0F1E33);
  static const Color bgElevated = Color(0xFF162944);
  static const Color accentCyan = Color(0xFF22D3EE);
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color successGreen = Color(0xFF34D399);
  static const Color warningAmber = Color(0xFFFBBF24);
  static const Color dangerRed = Color(0xFFF87171);
  static const Color borderSubtle = Color(0xFF1E3A5F);

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bgPrimary,
      colorScheme: const ColorScheme.dark(
        primary: accentCyan,
        onPrimary: Color(0xFF04111D),
        secondary: accentBlue,
        onSecondary: Color(0xFF04111D),
        surface: bgSurface,
        onSurface: textPrimary,
        error: dangerRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgPrimary,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgElevated,
        hintStyle: const TextStyle(color: textSecondary),
        labelStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentCyan, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentCyan,
          foregroundColor: const Color(0xFF04111D),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgSurface,
        indicatorColor: accentCyan.withValues(alpha: 0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: accentCyan);
          }
          return const IconThemeData(color: textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: accentCyan,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            );
          }
          return const TextStyle(color: textSecondary, fontSize: 12);
        }),
      ),
    );
  }

  static Color priorityColor(String? priority) {
    switch ((priority ?? '').toUpperCase()) {
      case 'CRITICAL':
      case 'HIGH':
        return dangerRed;
      case 'MEDIUM':
        return warningAmber;
      case 'LOW':
        return successGreen;
      default:
        return textSecondary;
    }
  }

  static Color statusColor(String? status) {
    switch ((status ?? '').toUpperCase()) {
      case 'RESOLVED':
      case 'VERIFIED':
        return successGreen;
      case 'IN_PROGRESS':
      case 'ASSIGNED':
        return accentBlue;
      case 'REJECTED':
        return dangerRed;
      default:
        return warningAmber;
    }
  }
}
