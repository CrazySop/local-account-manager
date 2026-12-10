import 'package:flutter/material.dart';

/// The bundled variable font covers the UI's Chinese, Latin and numerals.
const vaultFontFamily = 'VaultSansSC';

const _fontFallback = <String>[
  'Microsoft YaHei',
  'PingFang SC',
  'Noto Sans CJK SC',
  'WenQuanYi Micro Hei',
  'sans-serif',
];

/// 手调的配色与组件主题。不用 ColorScheme.fromSeed——它生成的中间色发灰发脏。
class AppColors {
  const AppColors._();

  // 品牌主色：深青绿，克制使用
  static const accent = Color(0xFF0C7377);
  static const accentDark = Color(0xFF63C5C9);

  // 浅色
  static const lightBg = Color(0xFFF5F6F8);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightFill = Color(0xFFEDF0F3);
  static const lightBorder = Color(0xFFE2E6EB);
  static const lightText = Color(0xFF1C2128);
  static const lightTextSecondary = Color(0xFF5B6470);

  // 深色
  static const darkBg = Color(0xFF121518);
  static const darkSurface = Color(0xFF1B1F24);
  static const darkFill = Color(0xFF262B31);
  static const darkBorder = Color(0xFF31373E);
  static const darkText = Color(0xFFE6E9ED);
  static const darkTextSecondary = Color(0xFF98A1AC);

  static const vaultInk = Color(0xFF153D3A);
  static const vaultPine = Color(0xFF20504A);
  static const vaultNight = Color(0xFF152F2D);
  static const vaultMint = Color(0xFFB6DFD0);
  static const vaultPaper = Color(0xFFF1FAF5);
}

ThemeData buildAppTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final accent = light ? AppColors.accent : AppColors.accentDark;
  final bg = light ? AppColors.lightBg : AppColors.darkBg;
  final surface = light ? AppColors.lightSurface : AppColors.darkSurface;
  final fill = light ? AppColors.lightFill : AppColors.darkFill;
  final border = light ? AppColors.lightBorder : AppColors.darkBorder;
  final text = light ? AppColors.lightText : AppColors.darkText;
  final textSecondary = light ? AppColors.lightTextSecondary : AppColors.darkTextSecondary;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: light ? Colors.white : const Color(0xFF0B2A2C),
    secondary: accent,
    onSecondary: light ? Colors.white : const Color(0xFF0B2A2C),
    error: light ? const Color(0xFFB3372F) : const Color(0xFFE5736C),
    onError: Colors.white,
    surface: surface,
    onSurface: text,
    surfaceContainerHighest: fill,
    outline: border,
    outlineVariant: border,
    shadow: Colors.black,
    inverseSurface: light ? darkSurfaceColor : lightSurfaceColor,
    onInverseSurface: light ? AppColors.darkText : AppColors.lightText,
    inversePrimary: light ? AppColors.accentDark : AppColors.accent,
    surfaceTint: Colors.transparent,
  );

  final base = Typography.material2021().englishLike.apply(
    fontFamily: vaultFontFamily,
    fontFamilyFallback: _fontFallback,
    bodyColor: text,
    displayColor: text,
  );
  final textTheme = base.copyWith(
    headlineSmall: base.headlineSmall!.copyWith(
      fontSize: 25,
      height: 1.28,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: base.titleLarge!.copyWith(
      fontSize: 22,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: base.titleMedium!.copyWith(
      fontSize: 16,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: base.titleSmall!.copyWith(
      fontSize: 14,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: base.bodyLarge!.copyWith(fontSize: 15, height: 1.5, letterSpacing: 0),
    bodyMedium: base.bodyMedium!.copyWith(fontSize: 14, height: 1.5, letterSpacing: 0),
    bodySmall: base.bodySmall!.copyWith(fontSize: 12.5, height: 1.5, letterSpacing: 0, color: textSecondary),
    labelLarge: base.labelLarge!.copyWith(
      fontSize: 14,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: base.labelMedium!.copyWith(fontSize: 12.5, height: 1.4, letterSpacing: 0, color: textSecondary),
  );

  InputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: bg,
    fontFamily: vaultFontFamily,
    fontFamilyFallback: _fontFallback,
    textTheme: textTheme,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    splashFactory: InkSparkle.splashFactory,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: inputBorder(Colors.transparent),
      enabledBorder: inputBorder(Colors.transparent),
      focusedBorder: inputBorder(accent, 1.4),
      errorBorder: inputBorder(scheme.error),
      focusedErrorBorder: inputBorder(scheme.error, 1.4),
      labelStyle: textTheme.bodyMedium!.copyWith(color: textSecondary),
      floatingLabelStyle: textTheme.labelMedium!.copyWith(color: accent),
      hintStyle: textTheme.bodyMedium!.copyWith(color: textSecondary),
      prefixIconColor: textSecondary,
      suffixIconColor: textSecondary,
    ),
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      titleTextStyle: textTheme.titleLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: border),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: textSecondary)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      extendedTextStyle: textTheme.labelLarge,
      backgroundColor: accent,
      foregroundColor: light ? Colors.white : const Color(0xFF0B2A2C),
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 17),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: surface),
    listTileTheme: ListTileThemeData(
      iconColor: textSecondary,
      textColor: text,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accent;
        }
        return textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accent.withValues(alpha: 0.25);
        }
        return fill;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    tabBarTheme: const TabBarThemeData(dividerColor: Colors.transparent),
  );
}

const darkSurfaceColor = Color(0xFF1B1F24);
const lightSurfaceColor = Color(0xFFFFFFFF);
