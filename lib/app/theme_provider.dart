import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Using NotifierProvider (modern Riverpod 2.x+)
final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.light; // Initial state
  }

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}

// App Colors - Abstracting for Glass Theme
class GlassTheme {
  final Brightness brightness;
  
  const GlassTheme(this.brightness);

  Color get backgroundBase => brightness == Brightness.light ? const Color(0xFFE0F7FA) : const Color(0xFF102027);
  Color get glassColor => brightness == Brightness.light ? Colors.white.withOpacity(0.4) : Colors.black.withOpacity(0.4);
  Color get glassBorder => brightness == Brightness.light ? Colors.white.withOpacity(0.6) : Colors.white.withOpacity(0.1);
  Color get textPrimary => brightness == Brightness.light ? Colors.teal.shade900 : Colors.teal.shade50;
  Color get textSecondary => brightness == Brightness.light ? Colors.teal.shade900.withOpacity(0.5) : Colors.teal.shade50.withOpacity(0.5);
  Color get blob1 => brightness == Brightness.light ? Colors.teal.shade200 : Colors.teal.shade900;
  Color get blob2 => brightness == Brightness.light ? Colors.cyan.shade100 : Colors.purple.shade900;
  
  static GlassTheme of(BuildContext context) {
    return GlassTheme(Theme.of(context).brightness);
  }
}
