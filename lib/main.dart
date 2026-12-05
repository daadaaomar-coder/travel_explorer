import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/countryprov.dart';
import 'screens/explorescreen.dart';
import 'providers/tripsprov.dart';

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
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ExploreScreen(),
    );
  }
}