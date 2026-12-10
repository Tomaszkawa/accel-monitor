import 'package:material_ui/material_ui.dart';

class AppColors {
  static const bg = Color(0xFF0E141B);
  static const surface = Color(0xFF172029);
  static const surfaceAlt = Color(0xFF1E2A36);
  static const border = Color(0xFF2A3A4A);
  static const text = Color(0xFFE8EEF4);
  static const muted = Color(0xFF8FA3B5);
  static const accent = Color(0xFF3DDC97);
  static const accentDim = Color(0xFF2A9B6C);
  static const warn = Color(0xFFE6B35A);
  static const danger = Color(0xFFE35D5D);
  static const offline = Color(0xFF6B7C8C);
  static const chartX = Color(0xFF5B9BD5);
  static const chartY = Color(0xFF3DDC97);
  static const chartZ = Color(0xFFE6B35A);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.chartX,
      surface: AppColors.surface,
      error: AppColors.danger,
      onPrimary: Color(0xFF062216),
      onSurface: AppColors.text,
    ),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dividerColor: AppColors.border,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceAlt,
      contentTextStyle: const TextStyle(color: AppColors.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

Color linkColor(String link) {
  switch (link) {
    case 'ONLINE':
      return AppColors.accent;
    case 'DEGRADED':
      return AppColors.warn;
    case 'DISCOVERED':
      return AppColors.chartX;
    case 'ERROR':
      return AppColors.danger;
    case 'OFFLINE':
    default:
      return AppColors.offline;
  }
}
