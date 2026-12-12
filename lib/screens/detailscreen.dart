import 'package:flutter/material.dart';
import '../models/country.dart';
import '../models/weather.dart';
import '../services/weatherserv.dart';
import 'package:provider/provider.dart';
import '../providers/countryprov.dart';
import 'addtripscreen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Weather> _weather;

  @override
  void initState() {
    super.initState();
    _loadWeather();           // appel API ici, PAS dans build()
  }

  void _loadWeather() {
    _weather = WeatherService()
        .fetchWeather(widget.country.lat, widget.country.lng);
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;

    return Scaffold(
            appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            icon: Icon(
              context.watch<CountryProvider>().isFavorite(country.name)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () =>
                context.read<CountryProvider>().toggleFavorite(country.name),
          ),
        ],
      ),   // flèche retour automatique
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.network(
            country.flagUrl,
            height: 150,
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.flag, size: 150, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: const Text('Capital'),
            subtitle: Text(country.capital),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Region'),
            subtitle: Text(country.region),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Population'),
            subtitle: Text('${country.population}'),
          ),
          ListTile(
            leading: const Icon(Icons.payments),
            title: const Text('Currency'),
            subtitle: Text(country.currency.isEmpty ? 'N/A' : country.currency),
          ),
          ListTile(
            leading: const Icon(Icons.flight),
            title: const Text('Distance from Tunis'),
            subtitle: Text('${country.distanceFromTunis.round()} km'),
          ),
                    ElevatedButton.icon(
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddTripScreen(destination: country.name),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const Text(
            'Current weather',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<Weather>(
            future: _weather,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Text('Could not load the weather'),
                    TextButton(
                      onPressed: () => setState(_loadWeather),
                      child: const Text('Retry'),
                    ),
                  ],
                );
              }
              final weather = snapshot.data!;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.thermostat, size: 40),
                  title: Text('${weather.temperature} °C'),
                  subtitle: Text('Wind: ${weather.windspeed} km/h'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}