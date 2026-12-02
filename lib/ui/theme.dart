import 'package:flutter/material.dart';

/// Палитра по правилу 60-30-10: фон, поверхности, акцент.
class AppPalette {
  const AppPalette._({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.up,
    required this.down,
  });

  /// 60% — фон экрана.
  final Color background;

  /// 30% — карточки, панели, навигация.
  final Color surface;

  /// 30% — поля ввода и подложки внутри карточек.
  final Color surfaceMuted;
  final Color border;

  /// Крупные цифры — максимальный контраст; подписи и курсы — приглушённые.
  final Color text;
  final Color textMuted;

  /// 10% — кнопка конвертации, активные элементы, индикаторы.
  final Color accent;

  /// Смысловые цвета: рост курса и падение (а также ошибка ввода).
  final Color up;
  final Color down;

  static const light = AppPalette._(
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1F2F5),
    border: Color(0xFFE5E7EB),
    text: Color(0xFF111827),
    textMuted: Color(0xFF6B7280),
    accent: Color(0xFF2563EB),
    // Оттенки темнее #10B981 / #EF4444, чтобы текст читался на белом.
    up: Color(0xFF059669),
    down: Color(0xFFDC2626),
  );

  static const dark = AppPalette._(
    background: Color(0xFF121417),
    surface: Color(0xFF1E2229),
    surfaceMuted: Color(0xFF262B33),
    border: Color(0xFF2E343D),
    text: Color(0xFFF3F4F6),
    textMuted: Color(0xFF9CA3AF),
    accent: Color(0xFF5E8BFF),
    up: Color(0xFF10B981),
    down: Color(0xFFEF4444),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final scheme = ColorScheme.fromSeed(seedColor: p.accent, brightness: brightness).copyWith(
    primary: p.accent,
    onPrimary: Colors.white,
    primaryContainer: p.accent.withValues(alpha: 0.12),
    onPrimaryContainer: p.accent,
    secondaryContainer: p.accent.withValues(alpha: 0.12),
    onSecondaryContainer: p.accent,
    surface: p.background,
    onSurface: p.text,
    onSurfaceVariant: p.textMuted,
    surfaceContainerLowest: p.background,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surface,
    surfaceContainerHigh: p.surfaceMuted,
    surfaceContainerHighest: p.surfaceMuted,
    outlineVariant: p.border,
    error: p.down,
    tertiaryContainer: p.surfaceMuted,
    onTertiaryContainer: p.text,
  );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: p.background,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accent.withValues(alpha: 0.14),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? p.accent : p.textMuted),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          color: states.contains(WidgetState.selected) ? p.accent : p.textMuted,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surfaceMuted,
      labelStyle: TextStyle(color: p.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.accent, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
