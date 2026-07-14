import 'package:flutter/material.dart';

class AppTheme {
  // ── Palette names shown in Settings ───────────────────────────────────────
  static const List<String> paletteNames = [
    'Midnight Blue',
    'Rose Gold',
    'Forest Sage',
  ];

  // ── Seed colors kept for backward compat (not used for theming) ───────────
  static const List<Color> seedColors = [
    Color(0xFF1B4FD8),
    Color(0xFFB5485D),
    Color(0xFF2E7D52),
  ];

  // ── Per-palette color overrides ───────────────────────────────────────────
  static const List<Map<String, Color>> _light = [
    // 0 · Midnight Blue
    {
      'primary':             Color(0xFF1B4FD8),
      'onPrimary':           Color(0xFFFFFFFF),
      'primaryContainer':    Color(0xFFDBE4FF),
      'onPrimaryContainer':  Color(0xFF001257),
      'secondary':           Color(0xFF3B5BDB),
      'tertiary':            Color(0xFF7C3AED),
      'surface':             Color(0xFFF8F9FF),
      'surfaceContainerLow': Color(0xFFEEF1FF),
      'onSurface':           Color(0xFF0F172A),
      'onSurfaceVariant':    Color(0xFF4A5568),
      'outline':             Color(0xFFCBD5E1),
    },
    // 1 · Rose Gold
    {
      'primary':             Color(0xFF9D174D),
      'onPrimary':           Color(0xFFFFFFFF),
      'primaryContainer':    Color(0xFFFFE4EE),
      'onPrimaryContainer':  Color(0xFF4A0020),
      'secondary':           Color(0xFFBE185D),
      'tertiary':            Color(0xFFD97706),
      'surface':             Color(0xFFFFF8F9),
      'surfaceContainerLow': Color(0xFFFFEEF3),
      'onSurface':           Color(0xFF1A0010),
      'onSurfaceVariant':    Color(0xFF64404F),
      'outline':             Color(0xFFE5C0CC),
    },
    // 2 · Forest Sage
    {
      'primary':             Color(0xFF166534),
      'onPrimary':           Color(0xFFFFFFFF),
      'primaryContainer':    Color(0xFFDCFCE7),
      'onPrimaryContainer':  Color(0xFF052E16),
      'secondary':           Color(0xFF15803D),
      'tertiary':            Color(0xFF0E7490),
      'surface':             Color(0xFFF6FEF9),
      'surfaceContainerLow': Color(0xFFECFDF5),
      'onSurface':           Color(0xFF052E16),
      'onSurfaceVariant':    Color(0xFF3D6B52),
      'outline':             Color(0xFFBBF7D0),
    },
  ];

  static const List<Map<String, Color>> _dark = [
    // 0 · Midnight Blue
    {
      'primary':             Color(0xFF93AEFF),
      'onPrimary':           Color(0xFF00228C),
      'primaryContainer':    Color(0xFF0033CC),
      'onPrimaryContainer':  Color(0xFFDBE4FF),
      'secondary':           Color(0xFFADBCFF),
      'tertiary':            Color(0xFFD0BCFF),
      'surface':             Color(0xFF0B0F1A),
      'surfaceContainerLow': Color(0xFF111827),
      'onSurface':           Color(0xFFE2E8F4),
      'onSurfaceVariant':    Color(0xFF94A3B8),
      'outline':             Color(0xFF334155),
    },
    // 1 · Rose Gold
    {
      'primary':             Color(0xFFFFB3C6),
      'onPrimary':           Color(0xFF5C0028),
      'primaryContainer':    Color(0xFF7F0037),
      'onPrimaryContainer':  Color(0xFFFFD9E4),
      'secondary':           Color(0xFFFDA4AF),
      'tertiary':            Color(0xFFFCD34D),
      'surface':             Color(0xFF1A0010),
      'surfaceContainerLow': Color(0xFF2D0018),
      'onSurface':           Color(0xFFFFD7E3),
      'onSurfaceVariant':    Color(0xFFCB9BAB),
      'outline':             Color(0xFF6B3348),
    },
    // 2 · Forest Sage
    {
      'primary':             Color(0xFF86EFAC),
      'onPrimary':           Color(0xFF052E16),
      'primaryContainer':    Color(0xFF14532D),
      'onPrimaryContainer':  Color(0xFFBBF7D0),
      'secondary':           Color(0xFF6EE7B7),
      'tertiary':            Color(0xFF67E8F9),
      'surface':             Color(0xFF021A0C),
      'surfaceContainerLow': Color(0xFF052E16),
      'onSurface':           Color(0xFFDCFCE7),
      'onSurfaceVariant':    Color(0xFF86EFAC),
      'outline':             Color(0xFF166534),
    },
  ];

  // ── Public API ────────────────────────────────────────────────────────────
  // Pass index directly instead of MaterialColor
  static ThemeData lightTheme(int index) =>
      _build(_light[index.clamp(0, _light.length - 1)], Brightness.light);

  static ThemeData darkTheme(int index) =>
      _build(_dark[index.clamp(0, _dark.length - 1)], Brightness.dark);

  // Keep old MaterialColor overload so app.dart doesn't break
  // (we'll update app.dart below)
  static ThemeData lightThemeFromSeed(MaterialColor seed) =>
      lightTheme(seedColors.indexWhere((c) => c == seed.shade500).clamp(0, 2));

  // ── Internal builder ──────────────────────────────────────────────────────
  static ThemeData _build(Map<String, Color> o, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final cs = ColorScheme(
      brightness:           brightness,
      primary:              o['primary']!,
      onPrimary:            o['onPrimary']!,
      primaryContainer:     o['primaryContainer']!,
      onPrimaryContainer:   o['onPrimaryContainer']!,
      secondary:            o['secondary']!,
      onSecondary:          isDark ? Colors.black : Colors.white,
      secondaryContainer:   Color.lerp(o['secondary'], o['surface'], 0.82)!,
      onSecondaryContainer: o['secondary']!,
      tertiary:             o['tertiary']!,
      onTertiary:           isDark ? Colors.black : Colors.white,
      tertiaryContainer:    Color.lerp(o['tertiary'], o['surface'], 0.82)!,
      onTertiaryContainer:  o['tertiary']!,
      error:                isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
      onError:              isDark ? const Color(0xFF450A0A) : Colors.white,
      errorContainer:       isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
      onErrorContainer:     isDark ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
      surface:              o['surface']!,
      onSurface:            o['onSurface']!,
      onSurfaceVariant:     o['onSurfaceVariant']!,
      outline:              o['outline']!,
      outlineVariant:       Color.lerp(o['outline'], o['surface'], 0.5)!,
      shadow:               Colors.black,
      scrim:                Colors.black,
      inverseSurface:       o['onSurface']!,
      onInverseSurface:     o['surface']!,
      inversePrimary:       o['primaryContainer']!,
      surfaceTint:          o['primary']!,
    );

    return ThemeData(
      useMaterial3:          true,
      colorScheme:           cs,
      scaffoldBackgroundColor: o['surface'],

      // ── AppBar ──────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor:    o['surface'],
        foregroundColor:    o['onSurface'],
        elevation:          0,
        surfaceTintColor:   Colors.transparent,
        titleTextStyle: TextStyle(
          color:            o['onSurface'],
          fontSize:         20,
          fontWeight:       FontWeight.w700,
          letterSpacing:    -0.3,
        ),
        iconTheme: IconThemeData(color: o['onSurface']),
      ),

      // ── NavigationBar ───────────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:    o['surface'],
        surfaceTintColor:   Colors.transparent,
        elevation:          0,
        indicatorColor:     o['primaryContainer'],
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? o['onPrimaryContainer']
                : o['onSurfaceVariant'],
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? o['primary']
                : o['onSurfaceVariant'],
            fontSize:    12,
            fontWeight:  states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
          );
        }),
      ),

      // ── Card ────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color:     o['surfaceContainerLow'],
        elevation: 0,
        shape:     RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        margin:    EdgeInsets.zero,
      ),

      // ── Buttons ─────────────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: o['primary'],
          foregroundColor: o['onPrimary'],
          minimumSize:     const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: o['primary'],
          side:            BorderSide(color: o['primary']!, width: 1.5),
          minimumSize:     const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: o['primaryContainer'],
          foregroundColor: o['onPrimaryContainer'],
          elevation:       0,
          minimumSize:     const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // ── Input ───────────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled:     true,
        fillColor:  o['surfaceContainerLow'],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: o['outline']!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: o['outline']!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: o['primary']!, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(
              color: isDark
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFFDC2626)),
        ),
        labelStyle: TextStyle(color: o['onSurfaceVariant']),
        hintStyle:  TextStyle(
            color: o['onSurfaceVariant']!.withOpacity(0.6)),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),

      // ── Drawer ──────────────────────────────────────────────────────────
      drawerTheme: DrawerThemeData(
        backgroundColor: o['surface'],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight:    Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
      ),

      // ── BottomSheet ─────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: o['surface'],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      // ── Divider ─────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color:     o['outline']!.withOpacity(0.4),
        thickness: 1,
        space:     1,
      ),

      // ── ListTile ────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        iconColor: o['onSurfaceVariant'],
        titleTextStyle: TextStyle(
          color:      o['onSurface'],
          fontSize:   15,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: TextStyle(
          color:    o['onSurfaceVariant'],
          fontSize: 13,
        ),
      ),

      // ── Chip ────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor:    o['surfaceContainerLow'],
        selectedColor:      o['primaryContainer'],
        labelStyle: TextStyle(color: o['onSurface'], fontSize: 13),
        side: BorderSide(color: o['outline']!),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8)),
      ),

      // ── SnackBar ────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: o['onSurface'],
        contentTextStyle: TextStyle(color: o['surface'], fontSize: 14),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      // ── Dialog ──────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: o['surface'],
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          color:      o['onSurface'],
          fontSize:   18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          color:    o['onSurfaceVariant'],
          fontSize: 14,
          height:   1.5,
        ),
      ),

      // ── Switch ──────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? o['onPrimary']
            : o['onSurfaceVariant']),
        trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? o['primary']
            : o['outline']),
      ),

      // ── Typography ──────────────────────────────────────────────────────
      textTheme: _buildTextTheme(o['onSurface']!, o['onSurfaceVariant']!),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge:   TextStyle(color: primary,   fontWeight: FontWeight.w700, fontSize: 57, letterSpacing: -1.0),
      displayMedium:  TextStyle(color: primary,   fontWeight: FontWeight.w700, fontSize: 45, letterSpacing: -0.5),
      displaySmall:   TextStyle(color: primary,   fontWeight: FontWeight.w600, fontSize: 36),
      headlineLarge:  TextStyle(color: primary,   fontWeight: FontWeight.w700, fontSize: 32, letterSpacing: -0.5),
      headlineMedium: TextStyle(color: primary,   fontWeight: FontWeight.w700, fontSize: 28, letterSpacing: -0.3),
      headlineSmall:  TextStyle(color: primary,   fontWeight: FontWeight.w600, fontSize: 24),
      titleLarge:     TextStyle(color: primary,   fontWeight: FontWeight.w700, fontSize: 20, letterSpacing: -0.3),
      titleMedium:    TextStyle(color: primary,   fontWeight: FontWeight.w600, fontSize: 16),
      titleSmall:     TextStyle(color: primary,   fontWeight: FontWeight.w600, fontSize: 14),
      bodyLarge:      TextStyle(color: primary,   fontWeight: FontWeight.w400, fontSize: 16, height: 1.6),
      bodyMedium:     TextStyle(color: primary,   fontWeight: FontWeight.w400, fontSize: 14, height: 1.5),
      bodySmall:      TextStyle(color: secondary, fontWeight: FontWeight.w400, fontSize: 12, height: 1.4),
      labelLarge:     TextStyle(color: primary,   fontWeight: FontWeight.w600, fontSize: 14),
      labelMedium:    TextStyle(color: secondary, fontWeight: FontWeight.w500, fontSize: 12),
      labelSmall:     TextStyle(color: secondary, fontWeight: FontWeight.w500, fontSize: 11),
    );
  }
}