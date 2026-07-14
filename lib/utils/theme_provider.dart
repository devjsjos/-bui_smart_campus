import 'package:flutter/material.dart';

/// Fournisseur de thème pour le mode sombre/clair.
/// Utilisé via Provider dans toute l'application.
class ThemeProvider extends ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Bascule entre le mode clair et le mode sombre.
  void toggle() {
    _isDark = !_isDark;
    notifyListeners();
  }
}
