import 'package:flutter/material.dart';

class AppColors {
  // Common Colors
  static const Color _green = Color(0xFF2E5C48); // Deep Green
  static const Color _gold = Color(0xFFC5A059); // Muted Gold

  // Light Mode
  static const Color lightBackground = Colors.white;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
  static const Color white20 = Color(0x33FFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  
  static const Color lightPrimary = _green;
  static const Color lightAccent = _gold;
  static const Color lightText = Colors.black;

  // Dark Mode
  static const Color darkBackground = Colors.black;
  static const Color darkPrimary = _green;
  static const Color darkAccent = _gold;
  static const Color darkText = Colors.white;

  // Getters for usage
  static Color green(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightPrimary
        : darkPrimary;
  }

    // Getters for usage
  static Color cartColour(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightPrimary
        : lightAccent;
  }

    static Color cartTextColour(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? lightPrimary
        : lightAccent;
  }

  static Color gold(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightAccent
        : darkAccent;
  }

  static Color background(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightBackground
        : darkBackground;
  }

  static Color text(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? lightText
        : darkText;
  }
}
