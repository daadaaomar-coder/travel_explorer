import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';
import '../providers/tripsprov.dart';
import 'detailscreen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<CountryProvider>().favoriteCountries;
    final trips = context.watch<TripsProvider>().trips;

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          const Text('Favorites',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (favorites.isEmpty) const Text('No favorites yet'),
          for (final country in favorites)
            ListTile(
              title: Text(country.name),
              subtitle: Text(country.capital),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => DetailScreen(country: country)),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () => context
                    .read<CountryProvider>()
                    .toggleFavorite(country.name),
              ),
            ),
          const Divider(),
          const Text('Planned trips',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (trips.isEmpty) const Text('No trips planned yet'),
          for (final trip in trips)
            Card(
              child: ListTile(
                leading: const Icon(Icons.flight_takeoff),
                title: Text(trip.destination),
                subtitle: Text(
                  '${_format(trip.startDate)} → ${_format(trip.endDate)}'
                  '${trip.notes.isEmpty ? '' : '\n${trip.notes}'}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () =>
                      context.read<TripsProvider>().removeTrip(trip),
                ),
              ),
            ),
        ],
      ),
    );
  }
}