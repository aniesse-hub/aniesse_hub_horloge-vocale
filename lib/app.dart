import 'package:flutter/material.dart';

import 'screens/clock_screen.dart';

class AniesseHubApp extends StatelessWidget {
  const AniesseHubApp({super.key, this.showAds = true});

  final bool showAds;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF1E8278);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aniesse Hub',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        fontFamily: 'Roboto',
      ),
      home: ClockScreen(showAds: showAds),
    );
  }
}
