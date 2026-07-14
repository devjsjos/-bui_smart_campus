import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/app_data.dart';
import 'utils/theme.dart';
import 'utils/theme_provider.dart';
import 'screens/login_screen.dart';

/// Point d'entrée principal de l'application BUI Smart Campus.
void main() {
  runApp(
    // MultiProvider permet d'injecter AppData et ThemeProvider dans tout l'arbre.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppData()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const BuiApp(),
    ),
  );
}

/// Widget racine de l'application.
class BuiApp extends StatelessWidget {
  const BuiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute les changements de thème
    final themeProv = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'BIU Smart Campus',
      debugShowCheckedModeBanner: false,
      theme: BuiTheme.lightTheme,
      darkTheme: BuiTheme.darkTheme,
      themeMode: themeProv.themeMode,
      home: const LoginScreen(),
    );
  }
}
