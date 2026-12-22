import 'package:flutter/material.dart';

/// LifeQuest 全局色板：奶白纸面 + 墨黑线条 + 低饱和点缀色。
abstract final class AppColors {
  static const paper = Color(0xFFF7F5EE);
  static const paperDeep = Color(0xFFEFEBDF);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1B1A17);
  static const ink2 = Color(0xFF3A3833);
  static const gray = Color(0xFF8B8577);
  static const muted = Color(0xFFAFAA9B);
  static const line = Color(0xFFE9E4D7);
  static const line2 = Color(0xFFD9D3C3);
  static const lavender = Color(0xFFCFC7E6);
  static const lavenderSoft = Color(0xFFEDE9F6);
  static const tan = Color(0xFFE7DBC3);
  static const sage = Color(0xFFC6D8BB);
  static const peach = Color(0xFFF1C9B3);
  static const butter = Color(0xFFF3DFA9);
  static const sky = Color(0xFFBCD1E6);
  static const pink = Color(0xFFEFC5CC);
  static const danger = Color(0xFFB3564A);
}

/// 用于日历圆点、灵感标签等小面积点缀。
const List<Color> accentPalette = [
  Color(0xFFA9C79B),
  Color(0xFFE8C97C),
  Color(0xFFE5AC8B),
  Color(0xFFA4BFDB),
  Color(0xFFE3A6B1),
  Color(0xFFB7ABDB),
];

abstract final class AppText {
  static const h1 = TextStyle(
    fontFamily: 'CartoonTitle',
    fontSize: 42,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.24,
    letterSpacing: 1,
    shadows: [
      Shadow(color: Color(0x1A2A2620), offset: Offset(3, 3), blurRadius: 0),
    ],
  );
  static const h2 = TextStyle(
    fontFamily: 'CartoonTitle',
    fontSize: 30,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.3,
    letterSpacing: .6,
    shadows: [
      Shadow(color: Color(0x142A2620), offset: Offset(2, 2), blurRadius: 0),
    ],
  );
  static const h3 = TextStyle(
    fontSize: 24.5,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.3,
  );
  static const rowTitle = TextStyle(
    fontSize: 17.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    height: 1.35,
  );
  static const kicker = TextStyle(
    fontSize: 10.5,
    color: Color(0xFFA9A292),
    letterSpacing: 1.1,
    height: 1.3,
  );
  static const sub = TextStyle(
    fontSize: 13,
    color: Color(0xFF9C9585),
    letterSpacing: .1,
    height: 1.4,
  );
  static const group = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.gray,
    letterSpacing: 1.1,
  );
  static const body = TextStyle(
    fontSize: 14.5,
    color: AppColors.ink2,
    height: 1.7,
    letterSpacing: .2,
  );
  static const small = TextStyle(
    fontSize: 13,
    color: AppColors.gray,
    height: 1.6,
    letterSpacing: .2,
  );
  static const tiny = TextStyle(
    fontSize: 10.5,
    color: AppColors.muted,
    height: 1.5,
    letterSpacing: .3,
  );
}

ThemeData buildAppTheme({
  String? fontFamily,
  List<String>? fontFamilyFallback,
}) {
  const scheme = ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.paper,
    secondary: AppColors.lavender,
    onSecondary: AppColors.ink,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    error: AppColors.danger,
    onError: Colors.white,
  );

  return ThemeData(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    dividerColor: AppColors.line,
    visualDensity: VisualDensity.standard,
    textTheme: const TextTheme(
      displaySmall: AppText.h1,
      headlineSmall: AppText.h2,
      titleLarge: AppText.h3,
      titleMedium: AppText.rowTitle,
      bodyMedium: AppText.body,
      bodySmall: AppText.small,
      labelSmall: AppText.tiny,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(
        color: AppColors.paper,
        fontSize: 12,
        height: 1.5,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: AppColors.ink,
      headerForegroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.paper;
        return AppColors.ink;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.ink;
        return Colors.transparent;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.paper
            : AppColors.card,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.ink
            : AppColors.line2,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      isDense: true,
      border: InputBorder.none,
      hintStyle: TextStyle(color: AppColors.muted, fontSize: 12),
    ),
  );
}
