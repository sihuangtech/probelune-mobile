import 'package:material_ui/material_ui.dart';

/// 与网页面板共用的品牌色；状态色只用于表达监测结果。
@immutable
class ProbeColors extends ThemeExtension<ProbeColors> {
  const ProbeColors({
    required this.sky,
    required this.tideBack,
    required this.tideFront,
    required this.healthy,
    required this.partial,
    required this.down,
    required this.incomplete,
    required this.unknown,
  });
  final Color sky, tideBack, tideFront;
  final Color healthy, partial, down, incomplete, unknown;

  static const light = ProbeColors(
    sky: Color(0xff0f2a33),
    tideBack: Color(0xff14534f),
    tideFront: Color(0xff0b675f),
    healthy: Color(0xff19967e),
    partial: Color(0xffd08f24),
    down: Color(0xffcb4f4a),
    incomplete: Color(0xff8bbeb1),
    unknown: Color(0xffd3dcda),
  );
  static const dark = ProbeColors(
    sky: Color(0xff15262c),
    tideBack: Color(0xff174a47),
    tideFront: Color(0xff0f5a53),
    healthy: Color(0xff4fc7a8),
    partial: Color(0xffe3b057),
    down: Color(0xfff0817c),
    incomplete: Color(0xff3f7a70),
    unknown: Color(0xff3a4f55),
  );

  static ProbeColors of(BuildContext context) =>
      Theme.of(context).extension<ProbeColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  Color status(String? value) => switch (value) {
    'healthy' || 'success' => healthy,
    'partial' || 'pending' => partial,
    'down' || 'failed' || 'failure' => down,
    'incomplete' => incomplete,
    _ => unknown,
  };

  @override
  ProbeColors copyWith() => this;
  @override
  ProbeColors lerp(ProbeColors? other, double t) =>
      other == null || t < .5 ? this : other;
}

ThemeData probeTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xff0d1a1f) : const Color(0xfff1f5f3);
  final surface = dark ? const Color(0xff15262c) : Colors.white;
  final ink = dark ? const Color(0xffe3eeeb) : const Color(0xff10272f);
  final muted = dark ? const Color(0xffa3b8b5) : const Color(0xff50666d);
  final line = dark ? const Color(0xff2b3e44) : const Color(0xffdbe4e1);
  final accent = dark ? const Color(0xff69d5ba) : const Color(0xff08766b);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff087f73),
        brightness: brightness,
      ).copyWith(
        primary: accent,
        onPrimary: dark ? const Color(0xff06332b) : Colors.white,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: muted,
        outlineVariant: line,
        secondaryContainer: dark
            ? const Color(0xff164a43)
            : const Color(0xffd3ebe3),
        onSecondaryContainer: dark
            ? const Color(0xffc5f2e4)
            : const Color(0xff064a42),
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return base.copyWith(
    extensions: [dark ? ProbeColors.dark : ProbeColors.light],
    scaffoldBackgroundColor: paper,
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 13, color: muted),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: surface,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(accent, 2),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: surface,
      selectedColor: scheme.secondaryContainer,
      side: BorderSide(color: line),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.secondaryContainer,
    ),
  );
}
