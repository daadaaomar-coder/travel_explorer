import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';
import '../providers/themeprov.dart';
import '../widgets/countrycard.dart';
import 'mytripscreen.dart';
import 'comparescreen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();   // watch → AFFICHER
    final isDark = context.watch<ThemeProvider>().isDark;
    final countries = provider.filteredCountries;

    Widget body;
    if (provider.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 60),
            const SizedBox(height: 8),
            Text(provider.error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<CountryProvider>().loadCountries(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (countries.isEmpty) {
      body = const Center(child: Text('No country found'));
    } else {
      body = RefreshIndicator(
        onRefresh: () => context.read<CountryProvider>().loadCountries(),
        child: GridView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: countries.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.8,      // cartes postales un peu plus hautes
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) =>
              CountryCard(country: countries[index]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.travel_explore),
            SizedBox(width: 8),
            Text('Travel Explorer'),
          ],
        ),
        actions: [
          // Twist : comparer deux pays
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CompareScreen()),
            ),
          ),
          // Favoris → My Trips
          IconButton(
            icon: Badge.count(
              count: provider.favoritesCount,
              isLabelVisible: provider.favoritesCount > 0,
              child: const Icon(Icons.favorite),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyTripsScreen()),
            ),
          ),
          // Recharger (le pull to refresh ne marche pas à la souris sur Chrome)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CountryProvider>().loadCountries(),
          ),
          // Bonus : mode sombre / clair
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggle(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Accueil
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              'Where to next?',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text('Departing from Tunis'),
          ),
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search a country',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) =>
                  context.read<CountryProvider>().setSearch(value),
            ),
          ),
          // Filtre région + tri
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: provider.region,
                  items: [
                    for (final r in provider.regions)
                      DropdownMenuItem(value: r, child: Text(r)),
                  ],
                  onChanged: (value) =>
                      context.read<CountryProvider>().setRegion(value!),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: provider.sortBy,
                  items: const [
                    DropdownMenuItem(value: 'name', child: Text('Sort by name')),
                    DropdownMenuItem(
                        value: 'population', child: Text('Sort by population')),
                  ],
                  onChanged: (value) =>
                      context.read<CountryProvider>().setSortBy(value!),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}