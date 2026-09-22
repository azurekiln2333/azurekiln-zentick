import 'package:flutter/material.dart';

import 'pages/app_shell.dart';
import 'services/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await AppController.load();
  runApp(QfliClockApp(controller: controller));
}

class QfliClockApp extends StatelessWidget {
  const QfliClockApp({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colorScheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFFB83B2D),
          brightness: controller.settings.darkMode
              ? Brightness.dark
              : Brightness.light,
        );
        return MaterialApp(
          title: 'Qfli Clock',
          debugShowCheckedModeBanner: false,
          themeMode: controller.settings.darkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          theme: _buildTheme(colorScheme),
          darkTheme: _buildTheme(colorScheme),
          home: AppShell(controller: controller),
        );
      },
    );
  }

  ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: .35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
    );
  }
}
