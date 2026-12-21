import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';


/// Playful "sticker" look: flat colour, thick ink outlines, hard offset shadows.
class AppTheme {
  AppTheme._();

  static const Color ink = Color(0xFF2B2A4C);
  static const Color bg = Color(0xFFF4F0FF);
  static const Color violet = Color(0xFF6C4BFF);
  static const Color pink = Color(0xFFFF8FB1);
  static const Color yellow = Color(0xFFFFD25E);
  static const Color mint = Color(0xFF7FE0C3);
  static const Color danger = Color(0xFFE5484D);

  /// Hard, un-blurred shadow used on every "sticker" element.
  static List<BoxShadow> hardShadow([double d = 3]) =>
      [BoxShadow(color: ink, offset: Offset(d, d), blurRadius: 0)];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: violet,
      brightness: Brightness.light,
    ).copyWith(
      primary: violet,
      onPrimary: Colors.white,
      onSurface: ink, // default text colour of the whole app
      error: danger,
    );

    OutlineInputBorder border(Color c, [double w = 2]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        labelStyle:
            const TextStyle(color: ink, fontWeight: FontWeight.w600),
        prefixIconColor: ink,
        suffixIconColor: ink,
        border: border(ink),
        enabledBorder: border(ink),
        focusedBorder: border(violet, 2.6),
        errorBorder: border(danger),
        focusedErrorBorder: border(danger, 2.6),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: violet,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: violet,
          foregroundColor: Colors.white,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: violet,
          foregroundColor: Colors.white,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: ink, width: 2),
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ink, width: 2.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: yellow,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ink, width: 2),
        ),
        iconTheme: WidgetStateProperty.all(
          const IconThemeData(color: ink),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: ink,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: yellow,
        selectedIconTheme: IconThemeData(color: ink),
        unselectedIconTheme: IconThemeData(color: ink),
        selectedLabelTextStyle:
            TextStyle(color: ink, fontWeight: FontWeight.w800),
        unselectedLabelTextStyle:
            TextStyle(color: ink, fontWeight: FontWeight.w600),
      ),
      // لودينج بنفسجي بدل الأزرق الافتراضي
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: violet,
      ),
      // الـ Popup menu (زي القايمة اللي في الهوم) بنفس ستايل الاستيكر
      popupMenuTheme: PopupMenuThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        textStyle: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ink, width: 2),
        ),
      ),
      // الـ Chips (فلاتر الإكسبلور)
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: violet,
        surfaceTintColor: Colors.transparent,
        side: const BorderSide(color: ink, width: 2),
        showCheckmark: false,
        labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        secondaryLabelStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      }),
    );
  }
}
