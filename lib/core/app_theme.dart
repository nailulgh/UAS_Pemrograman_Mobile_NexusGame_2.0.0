import 'package:material_ui/material_ui.dart';

const bgPrimary = Color(0xFF0F0F23);
const bgSurface = Color(0xFF1E1C35);
const bgElevated = Color(0xFF27273B);
const brandPrimary = Color(0xFF7C3AED);
const brandSecondary = Color(0xFFA78BFA);
const accentAmber = Color(0xFFF59E0B);
const accentEmerald = Color(0xFF34D399);
const textPrimary = Color(0xFFF8FAFC);
const textSecondary = Color(0xFF94A3B8);
const borderSubtle = Color(0xFF312E51);

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bgPrimary,
  colorScheme: const ColorScheme.dark(
    primary: brandPrimary,
    onPrimary: Colors.white,
    secondary: brandSecondary,
    tertiary: accentAmber,
    surface: bgSurface,
    onSurface: textPrimary,
    onSurfaceVariant: textSecondary,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: bgPrimary,
    foregroundColor: textPrimary,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: bgSurface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: brandSecondary),
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: bgElevated,
    indicatorColor: brandPrimary,
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? Colors.white
            : textSecondary,
      ),
    ),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: brandSecondary),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: brandSecondary,
      side: const BorderSide(color: borderSubtle),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: bgElevated,
    contentTextStyle: TextStyle(color: textPrimary),
    actionTextColor: brandSecondary,
  ),
  chipTheme: ChipThemeData(
    backgroundColor: bgSurface,
    selectedColor: brandPrimary,
    checkmarkColor: Colors.white,
    labelStyle: WidgetStateTextStyle.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.selected)
            ? Colors.white
            : textPrimary,
      ),
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        color: states.contains(WidgetState.selected)
            ? brandPrimary
            : borderSubtle,
      ),
    ),
  ),
);
