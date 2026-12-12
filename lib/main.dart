import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/countryprov.dart';
import 'providers/tripsprov.dart';
import 'providers/themeprov.dart';
import 'screens/explorescreen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CountryProvider()
            ..loadCountries()
            ..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (_) => TripsProvider()..loadTrips(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

    // Thème "Sidi Bou Saïd" : bleu méditerranée + police Poppins
  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0057B8),
        brightness: brightness,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const ExploreScreen(),
    );
  }
}