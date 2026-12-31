import 'package:material_ui/material_ui.dart';

enum PillarType {
  fitness,
  nutrition,
  style,
  social,
  mindset,
  skills,
  growth,
}

class PillarConfig {
  const PillarConfig({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.displayFontFamily,
    required this.displayFontFallback,
    required this.displayFontWeight,
    required this.displayFontStyle,
    required this.displayLetterSpacing,
  });

  final PillarType type;
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String displayFontFamily;
  final List<String> displayFontFallback;
  final FontWeight displayFontWeight;
  final FontStyle displayFontStyle;
  final double displayLetterSpacing;

  String get assetPath => 'assets/data/$id.json';
  String get fileName => '$id.json';

  /// Distinct characterful typography reserved for pillar headers/titles.
  TextStyle headingStyle({double size = 22, Color? color}) {
    return TextStyle(
      fontFamily: displayFontFamily,
      fontFamilyFallback: displayFontFallback,
      fontSize: size,
      fontWeight: displayFontWeight,
      fontStyle: displayFontStyle,
      letterSpacing: displayLetterSpacing,
      color: color ?? const Color(0xFFF5F5F7),
      height: 1.15,
    );
  }

  /// Crisp, high-readability sans-serif for all tasks, habits, notes, and UI controls.
  TextStyle bodyStyle({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? const Color(0xFFF4F4F6),
      height: height ?? 1.4,
      letterSpacing: -0.1,
    );
  }

  ThemeData buildTheme() {
    const background = Color(0xFF0A0A0D);
    const surface = Color(0xFF121217);
    const surfaceElevated = Color(0xFF18181F);

    final colorScheme = ColorScheme.dark(
      primary: accentColor,
      onPrimary: const Color(0xFF0A0A0D),
      secondary: accentColor,
      onSecondary: const Color(0xFF0A0A0D),
      surface: surface,
      onSurface: const Color(0xFFF4F4F6),
      surfaceContainerHighest: surfaceElevated,
      outline: Colors.white.withValues(alpha: 0.08),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.35),
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentColor, width: 1.4),
        ),
      ),
    );
  }
}

const List<PillarConfig> sevenPillars = [
  PillarConfig(
    type: PillarType.fitness,
    id: 'fitness',
    title: 'FITNESS',
    subtitle: 'Strength & Conditioning',
    icon: Icons.fitness_center_rounded,
    accentColor: Color(0xFFF87171),
    displayFontFamily: 'Impact',
    displayFontFallback: ['Arial Narrow', 'Roboto', 'sans-serif'],
    displayFontWeight: FontWeight.w800,
    displayFontStyle: FontStyle.italic,
    displayLetterSpacing: 1.5,
  ),
  PillarConfig(
    type: PillarType.nutrition,
    id: 'nutrition',
    title: 'NUTRITION',
    subtitle: 'Fuel & Hydration',
    icon: Icons.restaurant_rounded,
    accentColor: Color(0xFFA3E635),
    displayFontFamily: 'Avenir Next',
    displayFontFallback: ['Helvetica Neue', 'Roboto', 'sans-serif'],
    displayFontWeight: FontWeight.w700,
    displayFontStyle: FontStyle.italic,
    displayLetterSpacing: 1.1,
  ),
  PillarConfig(
    type: PillarType.style,
    id: 'style',
    title: 'STYLE',
    subtitle: 'Wardrobe & Presence',
    icon: Icons.checkroom_rounded,
    accentColor: Color(0xFFFACC15),
    displayFontFamily: 'Georgia',
    displayFontFallback: ['Times New Roman', 'Noto Serif', 'serif'],
    displayFontWeight: FontWeight.w500,
    displayFontStyle: FontStyle.normal,
    displayLetterSpacing: 2.2,
  ),
  PillarConfig(
    type: PillarType.social,
    id: 'social',
    title: 'SOCIAL',
    subtitle: 'Connections & Community',
    icon: Icons.groups_rounded,
    accentColor: Color(0xFF60A5FA),
    displayFontFamily: 'Avenir',
    displayFontFallback: ['SF Pro Rounded', 'Nunito', 'sans-serif'],
    displayFontWeight: FontWeight.w700,
    displayFontStyle: FontStyle.italic,
    displayLetterSpacing: 0.9,
  ),
  PillarConfig(
    type: PillarType.mindset,
    id: 'mindset',
    title: 'MINDSET',
    subtitle: 'Clarity & Resilience',
    icon: Icons.psychology_rounded,
    accentColor: Color(0xFFC084FC),
    displayFontFamily: 'Bradley Hand',
    displayFontFallback: ['Marker Felt', 'Noteworthy', 'cursive'],
    displayFontWeight: FontWeight.w700,
    displayFontStyle: FontStyle.normal,
    displayLetterSpacing: 1.2,
  ),
  PillarConfig(
    type: PillarType.skills,
    id: 'skills',
    title: 'SKILLS',
    subtitle: 'Craft & Mastery',
    icon: Icons.laptop_mac_rounded,
    accentColor: Color(0xFF22D3EE),
    displayFontFamily: 'Menlo',
    displayFontFallback: ['SF Mono', 'Courier New', 'monospace'],
    displayFontWeight: FontWeight.w700,
    displayFontStyle: FontStyle.normal,
    displayLetterSpacing: 1.4,
  ),
  PillarConfig(
    type: PillarType.growth,
    id: 'growth',
    title: 'GROWTH',
    subtitle: 'Progress & Wealth',
    icon: Icons.trending_up_rounded,
    accentColor: Color(0xFF34D399),
    displayFontFamily: 'Futura',
    displayFontFallback: ['Trebuchet MS', 'Roboto', 'sans-serif'],
    displayFontWeight: FontWeight.w800,
    displayFontStyle: FontStyle.italic,
    displayLetterSpacing: 1.3,
  ),
];

PillarConfig pillarConfigFor(PillarType type) {
  return sevenPillars.firstWhere((p) => p.type == type);
}
