import 'package:flutter/material.dart';

import 'tokens.dart';

ThemeData buildAppTheme() {
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppTokens.radius),
  );
  OutlineInputBorder outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppTokens.radius),
    borderSide: BorderSide(color: color),
  );

  final scheme = const ColorScheme.dark().copyWith(
    primary: AppTokens.accent,
    onPrimary: AppTokens.onAccent,
    secondary: AppTokens.accentHover,
    onSecondary: AppTokens.onAccent,
    error: AppTokens.errorText,
    onError: AppTokens.onAccent,
    errorContainer: AppTokens.errorSurface,
    onErrorContainer: AppTokens.errorText,
    surface: AppTokens.surface,
    onSurface: AppTokens.text,
    onSurfaceVariant: AppTokens.textMuted,
    surfaceContainerLowest: AppTokens.background,
    surfaceContainerLow: AppTokens.surface,
    surfaceContainer: AppTokens.surface2,
    surfaceContainerHigh: AppTokens.surface3,
    surfaceContainerHighest: AppTokens.surface3,
    outline: AppTokens.borderStrong,
    outlineVariant: AppTokens.border,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Poppins',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppTokens.background,
  );

  TextStyle role(TextStyle? s, double size, FontWeight weight) =>
      s!.copyWith(fontSize: size, fontWeight: weight);
  final t = base.textTheme;
  final textTheme = t
      .copyWith(
        displaySmall: role(t.displaySmall, 28, FontWeight.w600),
        headlineSmall: role(t.headlineSmall, 24, FontWeight.w600),
        titleLarge: role(t.titleLarge, 20, FontWeight.w600),
        titleMedium: role(t.titleMedium, 16, FontWeight.w600),
        titleSmall: role(t.titleSmall, 14, FontWeight.w600),
        bodyLarge: role(t.bodyLarge, 16, FontWeight.w400),
        bodyMedium: role(t.bodyMedium, 14, FontWeight.w400),
        bodySmall: role(t.bodySmall, 13, FontWeight.w400),
        labelLarge: role(t.labelLarge, 14, FontWeight.w600),
        labelMedium: role(t.labelMedium, 12, FontWeight.w500),
        labelSmall: role(t.labelSmall, 11, FontWeight.w500),
      )
      .apply(
        fontFamily: 'Poppins',
        bodyColor: AppTokens.text,
        displayColor: AppTokens.text,
      );

  const borderSide = BorderSide(color: AppTokens.border);
  final sheetShape = const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  );
  Color? selectedAccent(Set<WidgetState> s, Color on, Color? off) =>
      s.contains(WidgetState.selected) ? on : off;

  final chipLabel = textTheme.labelMedium!.copyWith(
    color: WidgetStateColor.resolveWith(
      (s) => s.contains(WidgetState.disabled)
          ? AppTokens.textSubtle
          : selectedAccent(s, AppTokens.accent, AppTokens.textMuted)!,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppTokens.surface2,
      labelStyle: const TextStyle(color: AppTokens.textMuted),
      hintStyle: const TextStyle(color: AppTokens.textSubtle),
      errorStyle: const TextStyle(color: AppTokens.errorText),
      border: outline(AppTokens.border),
      enabledBorder: outline(AppTokens.border),
      focusedBorder: outline(AppTokens.accent),
      errorBorder: outline(AppTokens.errorBorder),
      focusedErrorBorder: outline(AppTokens.errorText),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppTokens.accent,
        foregroundColor: AppTokens.onAccent,
        minimumSize: const Size(64, 48),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppTokens.accent),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTokens.text,
        minimumSize: const Size(64, 48),
        side: const BorderSide(color: AppTokens.borderStrong),
        shape: shape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppTokens.textMuted),
    ),
    cardTheme: CardThemeData(
      color: AppTokens.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        side: borderSide,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppTokens.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppTokens.surface2,
      shape: sheetShape,
      showDragHandle: true,
      dragHandleColor: AppTokens.borderStrong,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppTokens.surface3,
      contentTextStyle: textTheme.bodyMedium,
      actionTextColor: AppTokens.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? (s.contains(WidgetState.selected) ? AppTokens.borderStrong : null)
            : selectedAccent(s, AppTokens.accent, null),
      ),
      checkColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? AppTokens.textMuted
            : AppTokens.onAccent,
      ),
      side: WidgetStateBorderSide.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) {
          return const BorderSide(color: AppTokens.textSubtle);
        }
        return s.contains(WidgetState.selected)
            ? BorderSide.none
            : const BorderSide(color: AppTokens.textMuted, width: 2);
      }),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) {
          return s.contains(WidgetState.selected)
              ? AppTokens.accentSurface
              : AppTokens.surface2;
        }
        return selectedAccent(s, AppTokens.accent, AppTokens.surface3);
      }),
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return AppTokens.textSubtle;
        return selectedAccent(s, AppTokens.onAccent, AppTokens.textMuted);
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => selectedAccent(s, AppTokens.accentSurface, AppTokens.surface2),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => selectedAccent(s, AppTokens.accent, AppTokens.textMuted),
        ),
        side: const WidgetStatePropertyAll(borderSide),
        textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppTokens.surface2,
      selectedColor: AppTokens.accentSurface,
      side: borderSide,
      // The chip resolves the style's colour per state; ChoiceChip reads
      // secondaryLabelStyle when selected, so both carry the same style.
      labelStyle: chipLabel,
      secondaryLabelStyle: chipLabel,
      checkmarkColor: AppTokens.accent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppTokens.surface,
      indicatorColor: AppTokens.accentSurface,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: selectedAccent(s, AppTokens.accent, AppTokens.textMuted),
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => textTheme.labelMedium!.copyWith(
          color: selectedAccent(s, AppTokens.accent, AppTokens.textMuted),
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppTokens.surface,
      indicatorColor: AppTokens.accentSurface,
      selectedIconTheme: const IconThemeData(color: AppTokens.accent),
      unselectedIconTheme: const IconThemeData(color: AppTokens.textMuted),
      selectedLabelTextStyle: textTheme.labelMedium!.copyWith(
        color: AppTokens.accent,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium!.copyWith(
        color: AppTokens.textMuted,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: AppTokens.accent,
      labelColor: AppTokens.text,
      unselectedLabelColor: AppTokens.textMuted,
      dividerColor: AppTokens.border,
    ),
    dividerTheme: const DividerThemeData(color: AppTokens.border, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppTokens.accent,
      linearTrackColor: AppTokens.surface3,
      circularTrackColor: AppTokens.surface3,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppTokens.surface3,
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      textStyle: textTheme.bodySmall,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppTokens.surface3,
      textStyle: textTheme.bodySmall,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? textTheme.bodySmall!.copyWith(color: AppTokens.textSubtle)
            : textTheme.bodySmall,
      ),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: textTheme.titleSmall,
      subtitleTextStyle: textTheme.bodySmall!.copyWith(
        color: AppTokens.textMuted,
      ),
      iconColor: AppTokens.textMuted,
    ),
  );
}
