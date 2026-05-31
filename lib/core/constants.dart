import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF2E7D32); // Finance Green
  static const Color secondary = Color(0xFFE8F5E9); // Light Mint
  static const Color accent = Color(0xFF1565C0); // Soft Blue
  static const Color background = Color(0xFFF9FBF9); // Clean White
  static const Color textBody = Color(0xFF1B1B1B); // Dark Grey
  static const Color textLight = Color(0xFF757575);
  static const Color income = Color(0xFF43A047);
  static const Color expense = Color(0xFFE53935);
  static const Color cardShadow = Color(0x1A000000);
}

class AppText {
  static const String welcomeTitle = "Welcome to Daily Expense Tracker";
  static const String welcomeDesc =
      "This app helps you track your daily expenses and income easily.";
  static const String start = "Get Started";
  static const String login = "Login";
  static const String register = "Register";
  static const String logout = "Logout";
  static const String incomeLabel = "Income";
  static const String expenseLabel = "Expense";
  static const String balanceLabel = "Total Balance";
  static const String addTransaction = "Add Transaction";
  static const String save = "Save";
  static const String history = "History";
  static const String reports = "Reports";
  static const String budget = "Budget";
  static const String settings = "Settings";
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.background,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textBody),
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textBody,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
