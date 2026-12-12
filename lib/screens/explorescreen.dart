import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';
import '../widgets/countrycard.dart';
import 'mytripscreen.dart';
import 'comparescreen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();   // watch → AFFICHER
    final countries = provider.filteredCountries;

    Widget body;
    if (provider.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
          ),
          itemBuilder: (context, index) =>
              CountryCard(country: countries[index]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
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
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search a country',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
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