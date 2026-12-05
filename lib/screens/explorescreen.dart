import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';
import '../widgets/countrycard.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();   // watch → AFFICHER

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
              onPressed: () =>
                  context.read<CountryProvider>().loadCountries(), // read → FAIRE
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else {
      body = GridView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: provider.countries.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        ),
        itemBuilder: (context, index) =>
            CountryCard(country: provider.countries[index]),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Explorer')),
      body: body,
    );
  }
}