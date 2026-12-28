import 'package:flutter/material.dart';

final class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.warning,
    required this.successTint,
    required this.warningTint,
    required this.errorTint,
  });

  final Color success;
  final Color warning;
  final Color successTint;
  final Color warningTint;
  final Color errorTint;

  @override
  StatusColors copyWith({
    Color? success,
    Color? warning,
    Color? successTint,
    Color? warningTint,
    Color? errorTint,
  }) => StatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    successTint: successTint ?? this.successTint,
    warningTint: warningTint ?? this.warningTint,
    errorTint: errorTint ?? this.errorTint,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) => StatusColors(
    success: Color.lerp(success, other?.success, t)!,
    warning: Color.lerp(warning, other?.warning, t)!,
    successTint: Color.lerp(successTint, other?.successTint, t)!,
    warningTint: Color.lerp(warningTint, other?.warningTint, t)!,
    errorTint: Color.lerp(errorTint, other?.errorTint, t)!,
  );
}

final class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.background,
    required this.brand,
    required this.onBrand,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroAccent,
    required this.heroLine,
  });

  final Color background;
  final Color brand;
  final Color onBrand;
  final Color hero;
  final Color onHero;
  final Color onHeroMuted;
  final Color heroAccent;
  final Color heroLine;

  @override
  BrandColors copyWith({
    Color? background,
    Color? brand,
    Color? onBrand,
    Color? hero,
    Color? onHero,
    Color? onHeroMuted,
    Color? heroAccent,
    Color? heroLine,
  }) => BrandColors(
    background: background ?? this.background,
    brand: brand ?? this.brand,
    onBrand: onBrand ?? this.onBrand,
    hero: hero ?? this.hero,
    onHero: onHero ?? this.onHero,
    onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    heroAccent: heroAccent ?? this.heroAccent,
    heroLine: heroLine ?? this.heroLine,
  );

  @override
  BrandColors lerp(BrandColors? other, double t) => BrandColors(
    background: Color.lerp(background, other?.background, t)!,
    brand: Color.lerp(brand, other?.brand, t)!,
    onBrand: Color.lerp(onBrand, other?.onBrand, t)!,
    hero: Color.lerp(hero, other?.hero, t)!,
    onHero: Color.lerp(onHero, other?.onHero, t)!,
    onHeroMuted: Color.lerp(onHeroMuted, other?.onHeroMuted, t)!,
    heroAccent: Color.lerp(heroAccent, other?.heroAccent, t)!,
    heroLine: Color.lerp(heroLine, other?.heroLine, t)!,
  );
}

abstract final class AppTheme {
  static const _orange = Color(0xFFF3951E);
  static const _headingFont = 'Montserrat';
  static const _bodyFont = 'BeVietnamPro';

  static final light = _build(
    brightness: .light,
    paper: const Color(0xFFFFFFFF),
    fill: const Color(0xFFECEEF1),
    line: const Color(0xFFE3E6EA),
    border: const Color(0xFF868D97),
    text: const Color(0xFF0F1114),
    subtext: const Color(0xFF5B626C),
    primary: const Color(0xFF0F1114),
    onPrimary: const Color(0xFFFFFFFF),
    link: const Color(0xFFA85400),
    error: const Color(0xFFB3261E),
    status: const StatusColors(
      success: Color(0xFF17663A),
      warning: Color(0xFF7A4F00),
      successTint: Color(0xFFE2F2E8),
      warningTint: Color(0xFFFBEFD0),
      errorTint: Color(0xFFFBE9E7),
    ),
    brand: const BrandColors(
      background: Color(0xFFF4F5F7),
      brand: _orange,
      onBrand: Color(0xFF0F1114),
      hero: Color(0xFF0F1114),
      onHero: Color(0xFFFFFFFF),
      onHeroMuted: Color(0xFFA3AAB4),
      heroAccent: _orange,
      heroLine: Color(0xFF2B2F35),
    ),
  );

  static final dark = _build(
    brightness: .dark,
    paper: const Color(0xFF17191C),
    fill: const Color(0xFF202327),
    line: const Color(0xFF2B2F35),
    border: const Color(0xFF666D78),
    text: const Color(0xFFF5F6F7),
    subtext: const Color(0xFFA3AAB4),
    primary: _orange,
    onPrimary: const Color(0xFF0E0F11),
    link: _orange,
    error: const Color(0xFFFF9C91),
    status: const StatusColors(
      success: Color(0xFF7FD1A0),
      warning: Color(0xFFF2C25E),
      successTint: Color(0xFF16301F),
      warningTint: Color(0xFF33290F),
      errorTint: Color(0xFF3A1A17),
    ),
    brand: const BrandColors(
      background: Color(0xFF0E0F11),
      brand: _orange,
      onBrand: Color(0xFF0E0F11),
      hero: Color(0xFF17191C),
      onHero: Color(0xFFF5F6F7),
      onHeroMuted: Color(0xFFA3AAB4),
      heroAccent: _orange,
      heroLine: Color(0xFF2B2F35),
    ),
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color paper,
    required Color fill,
    required Color line,
    required Color border,
    required Color text,
    required Color subtext,
    required Color primary,
    required Color onPrimary,
    required Color link,
    required Color error,
    required StatusColors status,
    required BrandColors brand,
  }) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _orange,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          secondary: link,
          onSecondary: paper,
          surface: paper,
          onSurface: text,
          onSurfaceVariant: subtext,
          surfaceContainerLowest: paper,
          surfaceContainerLow: paper,
          surfaceContainer: fill,
          surfaceContainerHigh: paper,
          surfaceContainerHighest: fill,
          surfaceTint: Colors.transparent,
          outline: border,
          outlineVariant: line,
          error: error,
          onError: paper,
          inverseSurface: text,
          onInverseSurface: paper,
          inversePrimary: _orange,
        );
    final textTheme = TextTheme(
      headlineLarge: _heading(text, 34, height: 1.15),
      headlineMedium: _heading(text, 26, height: 1.2),
      headlineSmall: _heading(text, 19, height: 1.3),
      titleLarge: _heading(text, 26, height: 1.2),
      titleMedium: _style(subtext, 13, .w600, letterSpacing: 0.4),
      titleSmall: _style(text, 16, .w600),
      bodyLarge: _style(text, 16, .w400),
      bodyMedium: _style(text, 16, .w400),
      bodySmall: _style(subtext, 14, .w400),
      labelLarge: _style(text, 16, .w600),
      labelMedium: _style(text, 12, .w500),
      labelSmall: _style(text, 13, .w600),
    );
    const corner = RoundedRectangleBorder(borderRadius: .all(.circular(14)));
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: const .all(.circular(14)),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      colorScheme: scheme,
      textTheme: textTheme,
      fontFamily: _bodyFont,
      scaffoldBackgroundColor: brand.background,
      extensions: [status, brand],
      appBarTheme: AppBarThemeData(
        backgroundColor: brand.background,
        foregroundColor: text,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        titleTextStyle: textTheme.headlineSmall,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: corner,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          foregroundColor: text,
          side: BorderSide(color: border),
          shape: corner,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const .symmetric(vertical: 12),
          foregroundColor: link,
          shape: corner,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: .all(.circular(18))),
        extendedTextStyle: textTheme.labelLarge,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: paper,
        contentPadding: const .symmetric(horizontal: 16, vertical: 17),
        labelStyle: textTheme.bodyLarge?.copyWith(color: subtext),
        floatingLabelStyle: textTheme.bodyLarge?.copyWith(color: subtext),
        helperStyle: textTheme.bodySmall,
        helperMaxLines: 3,
        errorStyle: textTheme.bodySmall?.copyWith(color: error),
        errorMaxLines: 3,
        enabledBorder: inputBorder(border),
        disabledBorder: inputBorder(line),
        focusedBorder: inputBorder(primary, 2),
        errorBorder: inputBorder(error),
        focusedErrorBorder: inputBorder(error, 2),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paper,
        elevation: 0,
        indicatorColor: primary,
        indicatorShape: const StadiumBorder(),
        iconTheme: .resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? onPrimary : subtext,
          ),
        ),
        labelTextStyle: .resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? textTheme.labelMedium?.copyWith(fontWeight: .w600)
              : textTheme.labelMedium?.copyWith(color: subtext),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: text,
        indicatorSize: .label,
        dividerColor: line,
        labelColor: text,
        unselectedLabelColor: subtext,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: paper,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: border,
        dragHandleSize: const Size(40, 4),
        clipBehavior: .antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: .vertical(top: .circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: paper,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: .all(.circular(20))),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: .floating,
        elevation: 0,
        backgroundColor: text,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: paper),
        shape: corner,
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStatePropertyAll(onPrimary),
        side: BorderSide(color: subtext, width: 2),
        shape: const RoundedRectangleBorder(borderRadius: .all(.circular(6))),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: link),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: link,
        selectionHandleColor: link,
      ),
    );
  }

  static TextStyle _heading(
    Color color,
    double size, {
    required double height,
  }) => _style(
    color,
    size,
    .w700,
    height: height,
    family: _headingFont,
    letterSpacing: -0.4,
  );

  static TextStyle _style(
    Color color,
    double size,
    FontWeight weight, {
    double height = 1.4,
    String family = _bodyFont,
    double letterSpacing = 0,
  }) => TextStyle(
    color: color,
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
  );
}
