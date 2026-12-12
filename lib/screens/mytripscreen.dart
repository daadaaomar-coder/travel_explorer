import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip.dart';
import '../providers/countryprov.dart';
import '../providers/tripsprov.dart';
import '../widgets/countrycard.dart';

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
        padding: const EdgeInsets.all(12),
        children: [
          const Text('Favorites',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (favorites.isEmpty)
            const Text('No favorites yet — tap a heart on a postcard!')
          else
            // Rangée de cartes postales qui défile horizontalement
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final country in favorites)
                    SizedBox(width: 160, child: CountryCard(country: country)),
                ],
              ),
            ),
          const SizedBox(height: 24),
          const Text('Boarding passes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            const Text('No trips planned yet — open a country and plan one!'),
          for (final trip in trips) _boardingPass(context, trip),
        ],
      ),
    );
  }

  // Un voyage affiché comme une carte d'embarquement
  Widget _boardingPass(BuildContext context, Trip trip) {
    final scheme = Theme.of(context).colorScheme;
    final daysLeft = trip.startDate.difference(DateTime.now()).inDays;
    final code = trip.destination.length >= 3
        ? trip.destination.substring(0, 3).toUpperCase()
        : trip.destination.toUpperCase();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Haut : TUN ✈ FRA
          Container(
            color: const Color(0xFF0057B8),   // bleu Sidi Bou Saïd fixe
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TUN',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text('Tunis', style: TextStyle(color: Colors.white70)),
                  ],
                ),
                const Expanded(
                  child: Icon(Icons.flight_takeoff,
                      color: Colors.white, size: 32),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(code,
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(trip.destination,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),
          // Bas : dates + compte à rebours + supprimer
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DATES',
                          style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text(
                        '${_format(trip.startDate)} → ${_format(trip.endDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (trip.notes.isNotEmpty)
                        Text(trip.notes,
                            style:
                                const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    daysLeft > 0 ? 'D-$daysLeft' : 'Bon voyage!',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<TripsProvider>().removeTrip(trip),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}