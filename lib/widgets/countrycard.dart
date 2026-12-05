import 'package:flutter/material.dart';
import '../models/country.dart';
import '../screens/detailscreen.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';

class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country});

  final Country country;

    @override
  Widget build(BuildContext context) {
      final isFav = context.watch<CountryProvider>().isFavorite(country.name);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              country.flagUrl,
              height: 60,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.flag, size: 60, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              country.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Text(country.capital, textAlign: TextAlign.center),
                        IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              color: Colors.red,
              onPressed: () =>
                  context.read<CountryProvider>().toggleFavorite(country.name),
            ),
          ],
        ),
      ),
    );
  }
}