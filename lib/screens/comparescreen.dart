import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../models/weather.dart';
import '../providers/countryprov.dart';
import '../services/weatherserv.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  Country? _countryA;
  Country? _countryB;
  Future<Weather>? _weatherA;
  Future<Weather>? _weatherB;

  // Choisir un pays = lancer SA météo une seule fois (pas dans build)
  void _selectA(Country? country) {
    setState(() {
      _countryA = country;
      _weatherA = WeatherService().fetchWeather(country!.lat, country.lng);
    });
  }

  void _selectB(Country? country) {
    setState(() {
      _countryB = country;
      _weatherB = WeatherService().fetchWeather(country!.lat, country.lng);
    });
  }

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountryProvider>().countries.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('Compare countries')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _picker(countries, _countryA, _selectA)),
              const SizedBox(width: 16),
              Expanded(child: _picker(countries, _countryB, _selectB)),
            ],
          ),
          const SizedBox(height: 24),
          if (_countryA == null || _countryB == null)
            const Center(child: Text('Choose two countries to compare'))
          else ...[
            _row('Capital', _countryA!.capital, _countryB!.capital),
            _row('Region', _countryA!.region, _countryB!.region),
            _row('Population', '${_countryA!.population}',
                '${_countryB!.population}'),
            _row('Area', '${_countryA!.area} km²', '${_countryB!.area} km²'),
            _row('Currency', _countryA!.currency, _countryB!.currency),
            Row(
              children: [
                const Expanded(
                  child: Text('Weather',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(child: _weatherText(_weatherA)),
                Expanded(child: _weatherText(_weatherB)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Menu déroulant pour choisir un pays
  Widget _picker(List<Country> countries, Country? selected,
      void Function(Country?) onChanged) {
    return DropdownButton<Country>(
      isExpanded: true,
      hint: const Text('Choose a country'),
      value: selected,
      items: [
        for (final c in countries)
          DropdownMenuItem(value: c, child: Text(c.name)),
      ],
      onChanged: onChanged,
    );
  }

  // Une ligne du tableau : libellé | pays A | pays B
  Widget _row(String label, String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(a)),
          Expanded(child: Text(b)),
        ],
      ),
    );
  }

  // La météo s'affiche quand elle arrive
  Widget _weatherText(Future<Weather>? future) {
    return FutureBuilder<Weather>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('N/A');
        if (!snapshot.hasData) return const Text('...');
        return Text('${snapshot.data!.temperature} °C');
      },
    );
  }
}