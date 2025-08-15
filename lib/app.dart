// --- lib/app.dart ---
import 'package:flutter/material.dart';
import 'services/theme_manager.dart';
import 'screens/main_screen.dart';
import 'globals.dart';

class MusifyMusicsApp extends StatelessWidget {
  const MusifyMusicsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder listens to theme changes and rebuilds the MaterialApp
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeManager.themeMode,
      builder: (_, mode, __) {
        return MaterialApp(
          title: 'Musify Musics',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Colors.white,
            scaffoldBackgroundColor: Colors.white,
            fontFamily: 'Inter',
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: Colors.black,
            scaffoldBackgroundColor: Colors.black,
            fontFamily: 'Inter',
            textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Colors.white),
              bodyMedium: TextStyle(color: Colors.white),
              titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black,
              elevation: 0,
            ),
          ),
          themeMode: mode,
          home: const MainScreen(),
        );
      },
    );
  }
}