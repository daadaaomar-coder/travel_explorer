import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class CountryService {
  static const apiKey = String.fromEnvironment('RC_API_KEY');

  Future<List<Country>> fetchCountries() async {
    final List<Country> countries = [];

    // 3 pages de 100 pays : offset 0, 100, 200
    for (final offset in [0, 100, 200]) {
      final url = Uri.parse(
        'https://api.restcountries.com/countries/v5?limit=100&offset=$offset'
        '&response_fields=names.common,flag.url_png,capitals,region,'
        'population,currencies,coordinates,area.kilometers',
      );

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $apiKey'},
      );

      if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      }
      if (response.statusCode == 429) {
        throw Exception('Quota reached');
      }
      if (response.statusCode != 200) {
        throw Exception('API error ${response.statusCode}: ${response.body}');
      }

      final data = jsonDecode(response.body)['data'];
      for (final json in data['objects']) {
        countries.add(Country.fromJson(json));
      }
    }

    return countries;
  }
}