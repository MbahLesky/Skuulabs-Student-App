// The app's look, taken from the agreed design: a pale blue "lab bench" ground with faint dots,
// white cards with soft shadows (no thick outlines), Lexend type and one blue accent.
import 'package:material_ui/material_ui.dart';

class Lab {
  static const ink = Color(0xFF13254A);
  static const muted = Color(0xFF55647F);
  static const blue = Color(0xFF1D4ED8);
  static const blueDark = Color(0xFF1E40AF);
  static const ground = Color(0xFFF5F8FE);
  static const dot = Color(0xFFDCE5F5);
  static const tabOn = Color(0xFFEAF1FF);
  static const line = Color(0xFFE6ECF6);
  static const soft = Color(0xFFEEF2F9);
  static const green = Color(0xFF166534);
  static const greenTint = Color(0xFFDCFCE7);
  static const yellow = Color(0xFFFACC15);

  static const font = 'Lexend';

  static List<BoxShadow> shadow = const [
    BoxShadow(color: Color(0x1413254A), blurRadius: 20, offset: Offset(0, 6)),
  ];

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: font,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, surface: Colors.white),
      scaffoldBackgroundColor: ground,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFAFC0DC),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: soft,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
