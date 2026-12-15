import 'package:material_ui/material_ui.dart';

import 'codelog_colors.dart';

/// Material 3 dark theme configured with a code-editor palette.
abstract final class CodeLogTheme {
  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: CodeLogColors.accent,
      brightness: Brightness.dark,
    );

    final colorScheme = baseScheme.copyWith(
      primary: CodeLogColors.accent,
      onPrimary: CodeLogColors.onAccent,
      primaryContainer: CodeLogColors.accentMuted,
      onPrimaryContainer: CodeLogColors.textPrimary,
      secondary: CodeLogColors.accent,
      onSecondary: CodeLogColors.onAccent,
      surface: CodeLogColors.surface,
      onSurface: CodeLogColors.textPrimary,
      onSurfaceVariant: CodeLogColors.textSecondary,
      surfaceContainerHighest: CodeLogColors.surfaceElevated,
      outline: CodeLogColors.border,
      outlineVariant: CodeLogColors.border,
      error: CodeLogColors.danger,
      onError: CodeLogColors.background,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CodeLogColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: CodeLogColors.surface,
        foregroundColor: CodeLogColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        shape: Border(
          bottom: BorderSide(color: CodeLogColors.border),
        ),
      ),
      cardTheme: CardThemeData(
        color: CodeLogColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: CodeLogColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CodeLogColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: CodeLogColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CodeLogColors.surfaceElevated,
        hintStyle: const TextStyle(color: CodeLogColors.textMuted),
        labelStyle: const TextStyle(color: CodeLogColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CodeLogColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CodeLogColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CodeLogColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CodeLogColors.danger),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CodeLogColors.surface,
        height: 66,
        indicatorColor: CodeLogColors.accent.withValues(alpha: 0.16),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? CodeLogColors.accent
                : CodeLogColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 20,
            color: selected
                ? CodeLogColors.accent
                : CodeLogColors.textSecondary,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: CodeLogColors.border,
        thickness: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: CodeLogColors.accent,
        foregroundColor: CodeLogColors.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CodeLogColors.surfaceElevated,
        selectedColor: CodeLogColors.accent.withValues(alpha: 0.18),
        side: const BorderSide(color: CodeLogColors.border),
        labelStyle: const TextStyle(
          fontFamily: 'monospace',
          color: CodeLogColors.textPrimary,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CodeLogColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: CodeLogColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: CodeLogColors.border),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CodeLogColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
