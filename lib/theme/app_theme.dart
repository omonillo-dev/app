import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Apple-style palette: the grouped-list grey canvas of iOS, white cards,
/// near-black text and the system blue as the only accent.
///
/// The older token names (violet, navy, brass, paper…) are kept so every
/// screen keeps compiling; they now resolve to the iOS equivalents.
class AppColors {
  // Canvas and surfaces (systemGroupedBackground, secondarySystemGroupedBackground…).
  static const Color bg = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceHigh = Color(0xFFFFFFFF);
  static const Color surfaceTop = Color(0xFFE9E9EE);
  static const Color stroke = Color(0xFFE3E3E8);
  static const Color separator = Color(0xFFD8D8DC);

  // Text (label, secondaryLabel, tertiaryLabel).
  static const Color text = Color(0xFF1C1C1E);
  static const Color textMuted = Color(0xFF6E6E73);
  static const Color textFaint = Color(0xFFAEAEB2);

  // Accent: iOS system blue.
  static const Color accent = Color(0xFF007AFF);
  static const Color accentDeep = Color(0xFF0060DF);
  static const Color accentSoft = Color(0xFFE6F0FF);
  static const Color indigoAccent = Color(0xFF5856D6);

  // Hero panels (welcome, profile, streak): deep night blue.
  static const Color hero = Color(0xFF0B1B3F);

  // Status.
  static const Color success = Color(0xFF34C759);
  static const Color successSoft = Color(0xFFE7F8EC);
  static const Color warning = Color(0xFFFF9500);
  static const Color warningSoft = Color(0xFFFFF3E0);
  static const Color danger = Color(0xFFFF3B30);
  static const Color payme = Color(0xFF00A9A5);

  // Legacy names, mapped onto the iOS palette.
  static const Color violet = accent;
  static const Color violetBright = accent;
  static const Color violetDeep = accentDeep;
  static const Color violetInk = accentSoft;
  static const Color lilac = accentDeep;
  static const Color night = hero;
  static const Color nightSoft = Color(0xFF13254D);
  static const Color nightRaised = surfaceHigh;
  static const Color navy = accent;
  static const Color navySoft = accent;
  static const Color indigo = indigoAccent;
  static const Color sky = Color(0xFF8EC5FF);
  static const Color tint = surfaceTop;
  static const Color brass = accent;
  static const Color brassBright = Color(0xFF64B5FF);
  static const Color brassDeep = accentDeep;
  static const Color brassSoft = warningSoft;
  static const Color brassText = Color(0xFFB25E00);
  static const Color ink = text;
  static const Color mist = textMuted;
  static const Color haze = textFaint;
  static const Color sand = bg;
  static const Color line = stroke;
  static const Color paper = surface;
}

/// Gradients: kept very quiet, as on iOS. Most surfaces are flat.
class AppGradients {
  static const LinearGradient violet = LinearGradient(
    colors: [Color(0xFF1A8CFF), AppColors.accent],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// The highlight banner: system blue into indigo.
  static const LinearGradient promo = LinearGradient(
    colors: [Color(0xFF0A84FF), Color(0xFF5E5CE6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Plain white card.
  static const LinearGradient card = LinearGradient(colors: [AppColors.surface, AppColors.surface]);

  static const LinearGradient brass = violet;

  /// Image placeholder: a soft blue-grey wash.
  static const LinearGradient night = LinearGradient(
    colors: [Color(0xFFE8F0FC), Color(0xFFD6E2F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navy = violet;
  static const LinearGradient aurora = promo;

  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF4CD964), AppColors.success],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const SweepGradient ring = SweepGradient(
    colors: [AppColors.accent, Color(0xFF5AC8FA), AppColors.accent],
    stops: [0, 0.6, 1],
  );
}

/// Shadows are barely there: iOS separates cards by colour, not by depth.
class AppShadows {
  static List<BoxShadow> soft = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> lifted = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 28, offset: const Offset(0, 10)),
  ];

  static List<BoxShadow> glow(Color color, {double alpha = 0.4}) => [
        BoxShadow(color: color.withValues(alpha: alpha * 0.45), blurRadius: 16, offset: const Offset(0, 6)),
      ];
}

class AppTheme {
  static const double radius = 16;

  static bool get isApple =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS);

  /// SF Pro (the system font) on iPhone, Inter everywhere else: the same
  /// neutral grotesque feel on both platforms.
  static String? get fontFamily => isApple ? null : GoogleFonts.inter().fontFamily;

  static ThemeData light() {
    final family = fontFamily;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.violet, brightness: Brightness.light).copyWith(
      primary: AppColors.violet,
      onPrimary: Colors.white,
      secondary: AppColors.violetBright,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textMuted,
      outline: AppColors.stroke,
      outlineVariant: AppColors.stroke,
      error: AppColors.danger,
    );

    final base = ThemeData(useMaterial3: true, brightness: Brightness.light, colorScheme: scheme, fontFamily: family);
    final text = base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text, fontFamily: family);

    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final buttonText = TextStyle(fontFamily: family, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.1);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: width));

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.black.withValues(alpha: 0.04),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1.2),
        headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1.0),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.8),
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45, color: AppColors.textMuted),
        bodySmall: text.bodySmall?.copyWith(color: AppColors.textMuted, height: 1.4),
        labelMedium: text.labelMedium?.copyWith(fontWeight: FontWeight.w500),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.accent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontFamily: family, color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.4),
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          backgroundColor: AppColors.violet,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.violet.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.white60,
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.separator, width: 1),
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.violetBright, textStyle: buttonText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        labelStyle: const TextStyle(color: AppColors.textMuted),
        hintStyle: const TextStyle(color: AppColors.textFaint),
        floatingLabelStyle: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w500),
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused) ? AppColors.violetBright : AppColors.textFaint,
        ),
        suffixIconColor: AppColors.textFaint,
        border: border(AppColors.stroke),
        enabledBorder: border(AppColors.stroke),
        focusedBorder: border(AppColors.violet, 1.6),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.6),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.violetBright,
        selectionColor: Color(0x44007AFF),
        selectionHandleColor: AppColors.violet,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xF21C1C1E),
        contentTextStyle: TextStyle(fontFamily: family, color: Colors.white, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.separator, thickness: 0.5, space: 0.5),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.violet,
        linearTrackColor: AppColors.surfaceTop,
      ),
      listTileTheme: const ListTileThemeData(iconColor: AppColors.violetBright),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceHigh,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
